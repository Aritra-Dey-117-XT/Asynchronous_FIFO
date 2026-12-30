onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/w_clk
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/w_rstn
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/w_inc
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/w_data
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/r_clk
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/r_rstn
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/r_inc
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/r_data
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/w_full
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/r_empty
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/wrt_itr
add wave -noupdate -radix hexadecimal /Async_FIFO_TB/rd_itr
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 171
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {2011136 ps}
