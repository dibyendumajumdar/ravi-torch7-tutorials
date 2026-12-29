-- Runs an example with what the 'th' shell used to provide: torch, paths, sys
-- and xlua are loaded, and the stand-ins in this folder are used for packages
-- that Suravi does not have. A real package, if installed, is used instead.
--
-- Run it from the folder of the example:
--    ravi ../suravi/run.lua [--jit=off|auto|full] [--batch] script.lua [options]
--
-- --batch   do not wait for a key press (tensor slicing examples)

local here = arg[0]:match('^(.*)[/\\][^/\\]*$') or '.'
package.path = './?.lua;' .. package.path .. ';' .. here .. '/?.lua'

local first = 1
while arg[first] and arg[first]:sub(1, 2) == '--' do
   local option = arg[first]
   local mode = option:match('^%-%-jit=(%a+)$')
   if mode and ravi then
      if mode == 'off' then ravi.jit(false)
      elseif mode == 'auto' then ravi.auto(true)
      elseif mode == 'full' then ravi.auto(true, 1)
      else error('unknown JIT mode: ' .. mode) end
   elseif option == '--batch' then
      neverstall = true
   elseif not mode then
      error('unknown option: ' .. option)
   end
   first = first + 1
end

local script = arg[first]
if not script then
   io.stderr:write('usage: ravi run.lua [--jit=off|auto|full] [--batch] script.lua [options]\n')
   os.exit(1)
end

local newarg = {[0] = script}
for i = first + 1, #arg do newarg[i - first] = arg[i] end
arg = newarg

require 'torch'
require 'paths'
require 'sys'
require 'xlua'

-- The examples create folders with 'mkdir -p', which Windows does not have.
if package.config:sub(1, 1) == '\\' then
   local execute = os.execute
   function os.execute(command)
      local dir = command and command:match('^%s*mkdir %-p "?([^"&;|]-)"?%s*$')
      if not dir then return execute(command) end
      local path
      for part in dir:gmatch('[^/\\]+') do
         path = path and (path .. '/' .. part) or (dir:find('^[/\\]') and '/' or '') .. part
         if not paths.dirp(path) then paths.mkdir(path) end
      end
      return paths.dirp(dir), 'exit', paths.dirp(dir) and 0 or 1
   end
end

local chunk = assert(loadfile(script))
chunk(table.unpack(arg))
