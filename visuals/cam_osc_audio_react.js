a.show()
a.setBins(6)
a.setCutoff(3)
var my_bpm = 65
s0.initCam()
a.setSmooth(.8)
osc(10, 0, () => a.fft[0] * 4)
  .diff(osc(30, -(0.5) / 115 * my_bpm / 2).kaleid(10))
  .modulate(src(s0))
  .out()

hush()
