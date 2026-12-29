package FIFO_seqitem_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"

    class FIFO_seqitem extends uvm_sequence_item;
        `uvm_object_utils(FIFO_seqitem)

        rand logic rst_n;
        rand logic wr_en;
        rand logic rd_en;
        rand logic [7:0] data_in;
        logic full;
        logic empty;
        logic overflow, underflow;
        logic [7:0] data_out;

        function new(string name = "FIFO_seqitem");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf("%s: rst_n = 0b%0b, wr_en = 0b%0b, rd_en = 0b%0b, data_in = %0b,/n
            full = 0b%0b, empty = 0b%0b, overflow = 0b%0b, underflow = 0b%0b, data_out = 0b%0b",
            super.convert2string(),rst_n, wr_en, rd_en, data_in, full, empty, overflow, 
            underflow, data_out);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("rst_n = 0b%0b, wr_en = 0b%0b, rd_en = 0b%0b, data_in = %0b",
            rst_n, wr_en, rd_en, data_in);
        endfunction

        // constraint 
        constraint rst_cst{
            rst_n dist{0:= 3, 1:= 97};
        }

        constraint wren_cst{
            wr_en dist{1:= 80, 0:= 20};
        }

        constraint rden_cst{
            rd_en dist{0:= 60, 1:= 40};
        }
    endclass

endpackage