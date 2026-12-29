-- Stand-in for 'gfx.js', which draws charts in a browser: skips the charts.
return {
   chart = function() print('<gfx.js> charts are not available, skipping') end
}
