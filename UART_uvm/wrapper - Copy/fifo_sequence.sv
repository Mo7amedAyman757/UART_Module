package FIFO_sequence_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_seqitem_pkg::*;

    class FIFO_reset_sequence extends uvm_sequence#(FIFO_seqitem);
        `uvm_object_utils(FIFO_reset_sequence)
        
        FIFO_seqitem rst_seqitem;

        function new(string name = "FIFO_reset_sequence");
            super.new(name);
        endfunction

        task body;
            rst_seqitem = FIFO_seqitem::type_id::create("rst_seqitem");
            start_item(rst_seqitem);
            rst_seqitem.rst_n = 1'b0;
            rst_seqitem.wr_en = 1'b0;
            rst_seqitem.rd_en = 1'b0;
            rst_seqitem.data_in = 7'b0;
            finish_item(rst_seqitem);
        endtask

    endclass


    class FIFO_write_sequence extends uvm_sequence#(FIFO_seqitem);
        `uvm_object_utils(FIFO_write_sequence)

        FIFO_seqitem write_seqitem;

        function new(string name = "FIFO_write_sequence");
            super.new(name);
        endfunction

        task body;
            write_seqitem = FIFO_seqitem::type_id::create("write_seqitem");
            repeat(8) begin
                start_item(write_seqitem);
                assert(write_seqitem.randomize() with {
                    rst_n == 1'b1;
                    wr_en == 1'b1;
                    rd_en == 1'b0;
                    data_in dist {[0:255] := 100};
                });
                finish_item(write_seqitem);
            end
        endtask

    endclass

    class FIFO_read_sequence extends uvm_sequence#(FIFO_seqitem);
        `uvm_object_utils(FIFO_read_sequence)

        FIFO_seqitem read_seqitem;

        function new(string name = "FIFO_read_sequence");
            super.new(name);
        endfunction

        task body;
            read_seqitem = FIFO_seqitem::type_id::create("read_seqitem");
            repeat(8) begin
                start_item(read_seqitem);
                assert(read_seqitem.randomize() with{
                    rst_n == 1'b1;
                    wr_en == 1'b0;
                    rd_en == 1'b1;
                    data_in dist {[0:255] := 100};
                });
                finish_item(read_seqitem);
            end
        endtask

    endclass

    class FIFO_main_sequence extends uvm_sequence#(FIFO_seqitem);
        `uvm_object_utils(FIFO_main_sequence)

        FIFO_seqitem main_seqitem;

        function new(string name = "FIFO_main_sequence");
            super.new(name);
        endfunction

        task body;
            main_seqitem = FIFO_seqitem::type_id::create("main_seqitem");
            repeat(10000) begin
                start_item(main_seqitem);
                assert(main_seqitem.randomize());
                finish_item(main_seqitem);
            end
        endtask

    endclass

endpackage