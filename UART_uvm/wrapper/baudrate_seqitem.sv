package baudrate_seqitem_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"

    class baudrate_seqitem extends uvm_sequence_item;
        `uvm_object_utils(baudrate_seqitem)

        rand logic rst_n;
        rand logic en;
        logic tick;

        function new(string name = "baudrate_seqitem");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf("%s, reset = 0b%0b, en = 0b%0b, tick = 0b%0b", super.convert2string(),rst_n, en, tick);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("reset = 0b%0b, en = 0b%0b",rst_n, en);
        endfunction

        // constraint 
        constraint rst_cst{
            rst_n dist{0 := 3, 1 := 97};
        }
        
        constraint en_cst{
            en inside {1};
        }

    endclass

endpackage