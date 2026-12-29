package RX_sequence_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_seqitem_pkg::*;

    class RX_reset_sequence extends uvm_sequence#(RX_seqitem);
        `uvm_object_utils(RX_reset_sequence)

        RX_seqitem RX_seq;

        function new(string name = "RX_reset_sequence");
            super.new(name); 
        endfunction

        task body();
            RX_seq = RX_seqitem::type_id::create("RX_seq");
            start_item(RX_seq);
            if(!RX_seq.randomize() with{rst_n == 1'b0;})
                `uvm_fatal(get_type_name(),"randomize failed")
            finish_item(RX_seq);
        endtask 

    endclass

    class RX_main_sequence extends uvm_sequence#(RX_seqitem);
        `uvm_object_utils(RX_main_sequence)

        RX_seqitem RX_seq;
        rand int unsigned num_frames;
        constraint c_n {num_frames inside {[20:50]};}

        function new(string name = "RX_main_sequence");
            super.new(name); 
        endfunction

        task body();
            repeat(num_frames) begin
                RX_seq = RX_seqitem::type_id::create("RX_seq");
                start_item(RX_seq);
                if(!RX_seq.randomize() with{rst_n == 1'b1;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(RX_seq);
            end
            
        endtask 

    endclass

    class RX_corner_sequence extends uvm_sequence#(RX_seqitem);
        `uvm_object_utils(RX_corner_sequence)

        RX_seqitem RX_seq;
        bit [7:0] patterns[] = '{8'h00, 8'hFF, 8'h55, 8'hAA, 8'h01, 8'h80, 8'h0F, 8'hF0};

        function new(string name = "RX_corner_sequence");
            super.new(name); 
        endfunction

        task body();
            foreach(patterns[i]) begin
                RX_seq = RX_seqitem::type_id::create("RX_seq");
                start_item(RX_seq);
                // idle_bits == 0 on some frames -> back-to-back frames
                if(!RX_seq.randomize() with{rst_n == 1'b1; data == local::patterns[i]; idle_bits inside {[0:1]};})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(RX_seq);
            end
        endtask 

    endclass

endpackage