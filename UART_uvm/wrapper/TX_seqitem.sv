package TX_seqitem_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"

    class TX_seqitem extends uvm_sequence_item;
        `uvm_object_utils(TX_seqitem)

        // signals 
        rand logic rst_n;
        logic s_tick;
        rand logic [7:0] tx_din;
        rand logic tx_start;
        logic tx_done_tick;
        logic tx_rd;
        logic tx;

        function new(string name = "TX_seqitem");
            super.new(name);
        endfunction //new()

        function string convert2string();
            return $sformatf("%s: rst_n = 0b%0b, s_tick = 0b%0b, tx_din = 0b%0b, tx_start = 0b%0b,/n
                            tx_done_tick = 0b%0b, tx_rd = 0b%0b, tx = 0b%0b",super.convert2string(),
                            rst_n, s_tick, tx_din, tx_start, tx_done_tick, tx_rd, tx);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("rst_n = 0b%0b, s_tick = 0b%0b, tx_din = 0b%0b, tx_start = 0b%0b",
                            rst_n, s_tick, tx_din, tx_start);
        endfunction
        // constraints
        
    endclass //className extends superClass

endpackage