-- Stand-in for the 'matio' package: reads uncompressed MATLAB 5 files, which
-- is what the coursera examples use. Numeric and character arrays with two
-- dimensions become tensors, cell arrays and structs become tables.

local torch = require 'torch'

local formats = {
   [1] = '<i1', [2] = '<I1', [3] = '<i2', [4] = '<I2', [5] = '<i4', [6] = '<I4',
   [7] = '<f', [9] = '<d', [12] = '<i8', [13] = '<I8', [16] = '<I1', [17] = '<I2'
}

-- returns type, number of bytes, position of the data, position of the next element
local function element(s, pos)
   local kind, size = string.unpack('<I4I4', s, pos)
   if kind > 0xffff then -- small element: size, type and data in 8 bytes
      return kind & 0xffff, kind >> 16, pos + 4, pos + 8
   end
   if kind == 15 then error('compressed MATLAB files are not supported') end
   return kind, size, pos + 8, pos + 8 + (size + 7) // 8 * 8
end

local function numbers(s, pos)
   local kind, size, data, nextpos = element(s, pos)
   local values = {}
   if size > 0 then
      local format = formats[kind] or error('unsupported MATLAB data type ' .. kind)
      local width = string.packsize(format)
      for i = 0, size // width - 1 do
         values[i + 1] = string.unpack(format, s, data + i * width)
      end
   end
   return values, nextpos
end

local function text(s, pos)
   local _, size, data, nextpos = element(s, pos)
   return s:sub(data, data + size - 1), nextpos
end

local function matrix(s, pos)
   local _, size, p, nextpos = element(s, pos)
   if size == 0 then return nil, nextpos end
   local flags, dims, name, value
   flags, p = numbers(s, p)
   dims, p = numbers(s, p)
   name, p = text(s, p)
   if #dims ~= 2 then error('only arrays with two dimensions are supported') end
   local class = flags[1] & 0xff
   if class == 1 then -- cell array
      value = {}
      for i = 1, dims[1] * dims[2] do value[i], p = matrix(s, p) end
   elseif class == 2 then -- struct
      if dims[1] * dims[2] ~= 1 then error('arrays of structs are not supported') end
      local width, names
      width, p = numbers(s, p)
      names, p = text(s, p)
      value = {}
      for i = 0, #names // width[1] - 1 do
         local field = names:sub(i * width[1] + 1, (i + 1) * width[1]):match('^%Z*')
         value[field], p = matrix(s, p)
      end
   elseif class == 4 or class >= 6 and class <= 15 then -- characters, numbers
      local values = numbers(s, p)
      -- MATLAB stores columns first
      value = #values == 0 and torch.Tensor()
         or torch.Tensor(values):view(dims[2], dims[1]):t():clone()
   else
      error('unsupported MATLAB array class ' .. class)
   end
   return value, nextpos, name
end

matio = {}

-- Returns the named variable, or a table of all variables if no name is given.
function matio.load(filename, name)
   local file = assert(io.open(filename, 'rb'))
   local s = file:read('a')
   file:close()
   local result, pos = {}, 129
   while pos <= #s do
      local value, nextpos, varname = matrix(s, pos)
      if varname then result[varname] = value end
      pos = nextpos
   end
   if name then return result[name] end
   return result
end

return matio
