package RX_seqitem_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"

    class RX_seqitem extends uvm_sequence_item;
        `uvm_object_utils(RX_seqitem)

        // Stimulus
        rand bit rst_n;
        bit rx;
        bit s_tick;
        rand bit [7:0] data;
        rand int unsigned idle_bits;
 
        // DUT outputs: 4-state so an X is not hidden as 0
        logic [7:0] rx_dout;

        logic rx_done_tick;

        function new(string name = "RX_seqitem");
            super.new(name); 
        endfunction

        function string convert2string();
            return $sformatf("rx_dout=0x%02h  rx_done_tick=%0b",
                            rx_dout, rx_done_tick);
        endfunction

        function string convert2string_stimulus();
            return rst_n ? $sformatf("FRAME data=0x%02h idle_bits=%0d", data, idle_bits)
                         : "RESET";
        endfunction
        
        // constraints 
        constraint c_rst {soft rst_n == 1'b1;}

        constraint c_idle {soft idle_bits inside {[1:3]}; }
    endclass

endpackage