run_file '/home/klim/Documents/sonic_pi/utils.rb'
use_debug false
use_bpm :link
set_link_bpm! 140
load_samples :loop_amen, :bd_boom

live_loop :clock do
  sleep 16
  # change_tempo 160, 0.25
  # puts current_bpm
end

# live_audio :minilogue, input: 1

live_loop :chooser, sync: :clock do
  time_warp 2 do
    chosen = [0, 1, 2, 3].choose
    set :choice, chosen
    chosen = 0 if chosen.nil?
  end
  sleep 16
end

with_fx :reverb do
  with_fx :gverb do
    with_fx :echo, phase: 0.1, mix: 0.5 do
      with_fx :flanger, phase: 16 do
        with_fx :wobble, smooth: 1, res: 0.5 do
          live_loop :chords, sync: :clock do
            use_synth :dpulse
            sequence = [(chord :d3, :M7, num_octaves: 3),
                        (chord :d3, :M7, num_octaves: 3),
                        (chord :cs3, :m7, num_octaves: 3),
                        (chord :e3, :M7, num_octaves: 3),
                        (chord :b3, :m7, num_octaves: 3),
                        (chord :a3, :M7, num_octaves: 3)]
            chosen = get[:choice]
            chosen = 0 if chosen.nil?
            puts chosen
            play sequence[chosen], attack: 4, release: 16, amp: 0.075
            sleep 16
          end
        end
      end
    end
  end
end


# live_audio :minilogue, input: 1

live_loop :arp, sync: :clock do
  # stop
  # use_synth :saw
  vals = (line 0.2, 0.35, steps: 3).ring.reflect

  speed = [0.25, 0.32, 0.4, 0.5].choose
  release_time = (range 0.2, 0.7, 0.05).choose

  with_fx :level, amp: vals.tick(:lfo) + 2, amp_slide: 16 do |fx|
    control fx, amp: vals[look(:lfo) + 1] + 2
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
            synth :sound_in, input: 1, sustain: 16
            (16 / speed).times do
              (midi (chord root_note, ch_type, num_octaves: 2).reflect.tick(:b), sustain: release_time)
              sleep speed
            # live_audio :minilogue, :stop
            end
          end
        end
      end
    end
  end
end

live_loop :break, sync: :clock do
  # stop
  amen = { name: :loop_amen, beat_stretch: 4 }
  vals = (line 100, 130, steps: 5).ring.reflect
  # tick_reset
  with_fx :distortion, distort: 0.2 do
    with_fx :hpf, cutoff: 65 do
      with_fx :rlpf, res: 0.25, cutoff: vals.tick(:lfo), cutoff_slide: 16 do |fx|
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

live_loop :kick, sync: :clock do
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
  speed = 0.5
  with_fx :level, amp: 1.9 do
    8.times do
      pattern = patterns.tick
      play_samples_pattern pattern, sounds, speed
    end
  end
end
