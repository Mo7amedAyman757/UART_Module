package baudrate_sequence_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_seqitem_pkg::*;

    class baudrate_reset_sequence extends uvm_sequence#(baudrate_seqitem);
        `uvm_object_utils(baudrate_reset_sequence)

        baudrate_seqitem seq_item;

        function new(string name = "baudrate_reset_sequence");
            super.new(name);
        endfunction

        task body;
            seq_item = baudrate_seqitem::type_id::create("seq_item");
            start_item(seq_item);
            seq_item.rst_n = 1'b0;
            seq_item.en = 1'b0;
            finish_item(seq_item);
        endtask

    endclass

    class baudrate_main_sequence extends uvm_sequence#(baudrate_seqitem);
        `uvm_object_utils(baudrate_main_sequence)

        baudrate_seqitem seq_item;

        function new(string name = "baudrate_main_sequence");
            super.new(name);
        endfunction

        task body;
            seq_item = baudrate_seqitem::type_id::create("seq_item");
            repeat(25000) begin
                start_item(seq_item);
                seq_item.rst_n = 1'b1;
                seq_item.en = 1'b1;
                finish_item(seq_item);
            end
        endtask
    endclass
    
endpackage