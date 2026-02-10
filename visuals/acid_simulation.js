s0.initVideo("/home/klim/Documents/sonic_pi/visuals/vids/charming_countryside_sunrise.mp4")
a.show()
a.setBins(3)

src(s0)
 .hue(.05)
 .saturate(() => a.fft[1]*.8 + 1.5)
 .modulate(noise(5,.025),() => a.fft[1]*0.005 + .001)
 .modulate(o0,() => a.fft[0]*0.02 + .001)
 .blend(o0,() => a.fft[0]*0.2 +.7)
 .blend(
   src(s0)
   .saturate(2)
   .kaleid(7), () => a.fft[0]*0.025)
.out()

hush()
