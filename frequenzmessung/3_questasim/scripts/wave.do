onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /first_example_tb/i_first_example/g_100ms
add wave -noupdate /first_example_tb/i_first_example/clk
add wave -noupdate /first_example_tb/i_first_example/clk_en
add wave -noupdate /first_example_tb/i_first_example/count1
add wave -noupdate /first_example_tb/i_first_example/count2
add wave -noupdate /first_example_tb/i_first_example/current_state
add wave -noupdate /first_example_tb/i_first_example/sw
add wave -noupdate /first_example_tb/i_first_example/sw_d1
add wave -noupdate /first_example_tb/i_first_example/sw_d2
add wave -noupdate /first_example_tb/i_first_example/hex
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1407 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 1
configure wave -timelineunits ns
update
WaveRestoreZoom {36011 ns} {40232 ns}
