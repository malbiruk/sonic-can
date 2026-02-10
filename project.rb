use_debug false
use_osc 'localhost', 51_000

# set_volume! 0.5

live_loop :bar do
  sample :loop_amen
  sleep sample_duration(:loop_amen)
end

live_loop :foo do
  sync :bar
  use_synth :prophet
  play :c1, release: 8, cutoff: rrand(70, 130)
  sleep 2
end

live_loop :chords do
  sync :bar
  use_synth :dpulse
  with_fx :reverb do
    play chord(:C3, :M7), release: 4, amp: 0.75
    sleep 2
  end
end
