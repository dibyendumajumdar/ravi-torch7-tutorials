Machine Learning with Torch7
============================

All the documentation for these tutorials is available on
this [page](https://github.com/clementfarabet/ipam-tutorials/tree/master/th_tutorials).

Running with Ravi
-----------------

The `suravi` folder has what is needed to run the examples with Ravi or Lua 5.3 and the
Torch7 libraries of [Suravi](https://github.com/dibyendumajumdar/Suravi):

* `run.lua` starts an example in the way the `th` shell did.
* `gendata.lua` makes small synthetic datasets. The original downloads are gone, and the real
  data can be used instead if you have it, as existing files are kept.
* The other files are small stand-ins for packages that Suravi does not have. If the real package
  is installed, it is used instead.

There are no plots and no image display. `1_getstarted` and `5_newmodules/1_dropout.lua` need an `image`
package with JPEG or PNG support. Suravi has this on Windows, and on Linux if the native libraries were found.

Make the datasets once, then run an example from its own folder:

```
ravi suravi/gendata.lua
cd 2_supervised
ravi ../suravi/run.lua doall.lua -size small -model linear -epochs 2
```

`doall.lua` runs without end unless `-epochs` is given. In `coursera_neural_nets/assignment2`,
`main.lua` takes an optional number of mini-batches.

These examples do not run, as they need packages that have no stand-in: `3_unsupervised` (`unsup`),
`4_graphicalmodels` (`gm`) and `6_cuda` (`cutorch`). `7_imagenet_classification` has not been tried; it needs JPEG
support and downloads a photograph and a network.
The `starter_code` folders are exercises to complete.
