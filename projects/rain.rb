use_debug false
use_osc "localhost", 51_000

use_bpm 130
set_volume! 0.5

# Hey everyone!
# I hope you're doing well!
# Welcome to this amazing journey

# This is flowers in your eyes
# I'll try to play some shoegazy atmospheric jungle for you today

# samps = "/home/klim/Documents/REAPER\ Media/library/samples/**"
# sample samps, "break", 39

use_random_seed 25

use_synth :pulse

with_fx :reverb do
  with_fx :echo, phase: 0.5, decay: 4 do
    loop do
      play choose(%i[C2 E2 G2 B2
                     C3 E3 G3 B3
                     C4 E4 G4 B4
                     C5 E5 G5 B5]),
           amp: rand, pan: rrand(-0.8, 0.8)
      sleep 0.5
    end
  end
end
