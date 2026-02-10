############################
#           SETUP          #
############################
# all useful functions will be in utils.sonicpi
# volume and link_bpm are global parameters,
# don't forget to comment set_link_bpm before manipulating tempo
run_file '/home/klim/Documents/sonic_pi/utils.rb'

# set_volume! 0.5
use_bpm :link
# set_link_bpm! 140

# created snippet for this called init

############################
#         METRONOME        #
############################
# to all new live_loop's add sync: :clock
# can change_tempo here for all track gradually
# (second parameter is step, can be float, 1 by default)
live_loop :clock do
  sleep 16
  # change_tempo 140
  # puts current_bpm
end

# created snippet for this called met

############################
#    AUTOMATION EXAMPLE    #
############################
# here i automate low-pass filter cutoff
# basically lfo between vals with loops_per_slide length,
# but can also be used as fade-in/out if add .ramp or .reverse.ramp to vals
# for fade-in/fade-out uncomment tick_reset while adding ramp and comment it
# back during fade-in/fade-out
# drawbacks: can't create lfo shorter than sleep value

# created snippet for this called lfo, see chopping sample loop

############################
#  SHOEGAZE GUITAR EXAMPLE #
############################
# create samples for all chords with different effects, voicings, strumming
# create a useful function to easily load desired samples
# create a useful function to play with them

############################
#  CHOPPING SAMPLE LOOP    #
############################
# create a function which will split the sample in equal parts using slice
# and then play different parts with different n_repeats using density
# also be able to pick different parameter values for each of the chops
# like pan amp fx

# here is an example, you can easily provide pitch pan and other attrs in sample hash
# for melodies instead of n.times can use ring of samples/sample attrs and ring of sleeps

live_loop :break, sync: :chords do
  # stop
  amen = { name: :loop_amen, beat_stretch: 4 }
  vals = (line 100, 130, steps: 5).ring.reflect
  # tick_reset
  loop_length = 16
  with_fx :distortion, distort: 0.3, amp: 0.8 do
    with_fx :hpf, cutoff: 65 do
      with_fx :rlpf, res: 0.25, cutoff: vals.tick(:lfo), cutoff_slide: loop_length do |fx|
        control fx, cutoff: vals[look(:lfo) + 1]
        3.times do
          psample amen
          sleep 4
        end
        # use_random_seed [122, 2543, 42, 666].choose
        8.times do
          chopped_amen = amen.dup
          chopped_amen[:num_slices] = 8
          chopped_amen[:slice] = pick
          chopped_amen[:rate] = [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -0.5, 0.5, 0.5].choose
          stutter_sample chopped_amen, [1, 1, 1, 1, 1, 1, 2, 2, 4].choose, 0.5
        end
      end
    end
  end
end

############################
#  REARRANGE BREAK/DRUMS   #
############################
# chop loop by transients or use one shot samples
# create hash with them and amount of repeats per beat -- stutter
# create string pattern with '-' as gaps and hash keys (one letter)
# play this pattern using function

# example with one-shot examples:
live_loop :kick, sync: :break do
  # stop
  sounds = {
    's' => [{ name: :bd_boom, rpitch: -3 }, 1],
    'k' => :bd_boom,
    'i' => [:bd_boom, 3]
  }
  patterns = ring(
    'ik--',
    '----',
    's---',
    '----',
    'k---',
    '----'
  ) + ring(
    's--s',
    '--i-'
  )
  pattern = patterns.tick
  with_fx :level, amp: 1.5 do
    play_samples_pattern pattern, sounds, 0.5
  end
end

# created snipped for this calles sp

# for transients rearrangement create separate snippet and functions
# similar logic with patterns but values in hash should be ints --
# n of onset and than when playing sample should be able to choose sample
# and add onset value in onset

############################
#   ANALOG SYNTH EXAMPLE   #
############################
# create function to send midi signals to synth
# play it using play_pattern_timed (if possible) or create similar function

############################
#           BASS           #
############################
# just use play_pattern_timed with sonic_pi synths
# or create a function to manipulate pitch and rhythm of oneshot melodic samples
# (similar to guitars)

############################
#      SONIC PI MELODY     #
############################
# try to generate some small random arpeggios
# need to be able to change sustain and sleep (tempo)

# example with random chords and arps:
live_loop :chooser, sync: :clock do
  # stop
  time_warp 2 do
    chosen = [0, 1, 2, 3].choose
    set :choice, chosen
    chosen = 0 if chosen.nil?
  end
  sleep 16
end

live_loop :chords, sync: :clock do
  use_synth :dpulse
  # stop
  with_fx :reverb do
    with_fx :gverb do
      with_fx :echo, phase: 0.1, mix: 0.5 do
        with_fx :flanger, phase: 16 do
          with_fx :wobble, smooth: 1, res: 0.5 do
            sequence = [(chord :d3, :M7, num_octaves: 3),
                        (chord :d3, :M7, num_octaves: 3),
                        (chord :cs3, :m7, num_octaves: 3),
                        (chord :e3, :M7, num_octaves: 3),
                        (chord :b3, :m7, num_octaves: 3),
                        (chord :a3, :M7, num_octaves: 3)]
            chosen = get[:choice]
            chosen = 0 if chosen.nil?
            puts chosen
            play sequence[chosen], attack: 4, release: 16, amp: 0.05
            sleep 16
          end
        end
      end
    end
  end
end

live_loop :arp, sync: :chords do
  # stop
  use_synth :saw
  vals = (line 0.2, 0.3, steps: 3).ring.reflect

  speed = [0.25, 0.32, 0.4, 0.5].choose
  release_time = (range 0.2, 0.7, 0.05).choose

  with_fx :level, amp: vals.tick(:lfo), amp_slide: 16 do |fx|
    control fx, amp: vals[look(:lfo) + 1]
    chosen = get[:choice]
    chosen = 0 if chosen.nil?
    puts chosen
    root_note = %i[d4 d4 cs4 e4 b4 a4][chosen]
    lad = [2, 4].include?(chosen) ? :m7 : :M7
    ch_type = [lad, :sus2].choose

    with_fx :reverb, mix: 0.8, room: vals.look(:lfo) * 1.5 * 4 * release_time, room_slide: 16 do |fx2|
      control fx2, room: vals[look(:lfo) + 1] * 2 * 4 * release_time
      with_fx :echo, phase: 0.1, decay: 0.1 do
        with_fx :panslicer, wave: 3, smooth: 0.2 do
          with_fx :rhpf, cutoff: 30 do
            (16 / speed).times do
              (play (chord root_note, ch_type, num_octaves: 2).reflect.tick(:b),
                    release: release_time)
              sleep speed
            end
          end
        end
      end
    end
  end
end

############################
#      FX/ATMOSPHERE       #
############################
# try to generate noise and trigger some samples

############################
#          VOCALS          #
############################
# as everything runs in loops, vocals samples should be atomic and repetetive

############################
#      HELM PADS/BASS      #
############################
# same as analog synth but different connection probably
# also try to configure multiple channels/instances (as analog can be only one)
