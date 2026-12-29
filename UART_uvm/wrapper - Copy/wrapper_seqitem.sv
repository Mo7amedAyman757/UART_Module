package wrapper_seqitem_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
   
    class wrapper_seqitem extends uvm_sequence_item;
        `uvm_object_utils(wrapper_seqitem)
        
        // signals
        rand logic rst_n;
        
        // baudrate signals
        rand logic baud_en;

        // tx & tx_fifo
        rand logic wr_uart, start_tx;
        rand logic [7:0] w_data; 

        logic tx_ref, tx_full_ref;
        logic tx_underflow_ref, tx_overflow_ref;
        logic tx_empty, tx_done_tick;

        // rx & rx_fifo
        rand logic rx_send;             // 1: driver sends rx_data as a frame on rx
        rand logic [7:0] rx_data;
        rand int unsigned rx_delay;     // idle clocks before the start bit
        logic rx;                       // rx line, sampled by the monitor
        rand logic rd_uart;
            
        logic [7:0] r_data_ref;
        logic rx_empty_ref;
        logic rx_full_ref;
        logic rx_underflow_ref, rx_overflow_ref;

        function new(string name = "wrapper_seqitem");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf("%s: %s, tx = %0b, r_data = 0x%0h, rx_empty = %0b, rx_full = %0b, tx_full = %0b, tx_underflow = %0b, tx_empty = %0b, tx_done_tick = %0b, rx_underflow = %0b, tx_overflow = %0b, rx_overflow = %0b",
                            super.convert2string(), convert2string_stimulus(), tx_ref, r_data_ref, rx_empty_ref, rx_full_ref,
                            tx_full_ref, tx_underflow_ref, tx_empty, tx_done_tick, rx_underflow_ref, tx_overflow_ref, rx_overflow_ref);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("rst_n = %0b, baud_en = %0b, wr_uart = %0b, w_data = 0x%0h, start_tx = %0b, rx_send = %0b, rx_data = 0x%0h, rd_uart = %0b",
                            rst_n, baud_en, wr_uart, w_data, start_tx, rx_send, rx_data, rd_uart);
        endfunction

        // constraints: up to one bit period, so tx and rx frames are not always aligned
        constraint c_rx_delay {soft rx_delay inside {[0:5208]};}

    endclass
    
endpackage