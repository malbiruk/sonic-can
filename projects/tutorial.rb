use_midi_logging true

# live_loop :midi_piano do
#   use_real_time
#   note, velocity = sync "/midi:minilogue_minilogue_minilogue___sound_32_1:1/note_on"
#   synth :piano, note: note, amp: 0.5 + velocity / 127.0
# end

live_audio :synth, input: 1

midi :e3, vel: 50, channel: 1, sustain: 5
