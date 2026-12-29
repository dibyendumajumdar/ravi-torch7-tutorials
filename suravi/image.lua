-- A small stand-in for the Torch7 'image' package, which Suravi does not have.
-- It has only what the examples need for training. There is no display and no
-- image file support; other functions raise an error that says so.

local torch = require 'torch'

image = {}

local function colorTransform(m)
   return function(input)
      local output = input.new():resizeAs(input):zero()
      for i = 1, 3 do
         for j = 1, 3 do output[i]:add(m[i][j], input[j]) end
      end
      return output
   end
end

image.rgb2yuv = colorTransform{
   { 0.299,    0.587,    0.114  },
   {-0.14713, -0.28886,  0.436  },
   { 0.615,   -0.51499, -0.10001}
}

function image.rgb2y(input)
   local output = input.new(1, input:size(2), input:size(3)):zero()
   output[1]:add(0.299, input[1]):add(0.587, input[2]):add(0.114, input[3])
   return output
end

function image.gaussian1D(size, sigma, amplitude, normalize, mean)
   sigma, amplitude, mean = sigma or 0.25, amplitude or 1, mean or 0.5
   local center = mean * size + 0.5
   local output = torch.Tensor(size)
   for i = 1, size do
      output[i] = amplitude * math.exp(-(((i - center) / (sigma * size)) ^ 2) / 2)
   end
   if normalize then output:div(output:sum()) end
   return output
end

-- Not the photograph: a generated 3x128x128 pattern with values from 0 to 1.
function image.lena()
   local output = torch.Tensor(3, 128, 128)
   for c = 1, 3 do
      for i = 1, 128 do
         for j = 1, 128 do
            output[c][i][j] = 0.5 + 0.5 * math.sin(i * c / 9 + j / 7)
         end
      end
   end
   return output
end

local noted
function image.display()
   if not noted then print('<image> display is not available, skipping') end
   noted = true
end

return setmetatable(image, {__index = function(_, name)
   error("image." .. tostring(name) .. " is not available: Suravi has only a small stand-in for the 'image' package", 2)
end})
