onerror {resume}
add wave -divider WRAPPER
add wave /wrapper_top/wrapper_vif/*
add wave -divider BAUDRATE
add wave /wrapper_top/baudrate_vif/*
add wave -divider TX_FSM
add wave /wrapper_top/tx_vif/*
add wave -divider TX_FIFO
add wave /wrapper_top/tx_fifo_vif/*
add wave -divider RX_FSM
add wave /wrapper_top/rx_vif/*
add wave -divider RX_FIFO
add wave /wrapper_top/rx_fifo_vif/*
