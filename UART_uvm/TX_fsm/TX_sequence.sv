package TX_sequence_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import TX_seqitem_pkg::*;

    class TX_reset_sequence extends uvm_sequence#(TX_seqitem);
        `uvm_object_utils(TX_reset_sequence)

        TX_seqitem seqitem;

        function new(string name = "TX_reset_sequence");
            super.new(name);
        endfunction //new()

        task body;
            seqitem = TX_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with{rst_n == 1'b0;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
        endtask
    endclass

    class TX_frame_sequence extends uvm_sequence#(TX_seqitem);
        `uvm_object_utils(TX_frame_sequence)

        TX_seqitem seqitem;

        function new(string name = "TX_frame_sequence");
            super.new(name);
        endfunction //new()

        bit [7:0] patterns[] = '{ 8'h55, 8'h00, 8'hFF, 8'h55, 8'hAA, 8'h01, 8'h02, 8'h7F, 8'h0F, 8'hF0, 8'h81, 8'hFE};

        task body;
            foreach(patterns[i]) begin
                seqitem = TX_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with{rst_n == 1'b1; tx_din == local::patterns[i];})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
        
    endclass //className extends superClass

    class TX_random_sequence extends uvm_sequence#(TX_seqitem);
        `uvm_object_utils(TX_random_sequence)

        TX_seqitem seqitem;

        function new(string name = "TX_random_sequence");
            super.new(name);
        endfunction //new()

        rand int unsigned num_frames;

        constraint frame_cst{num_frames inside{[20:50]};}

        task body;
            repeat(num_frames) begin
                seqitem = TX_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with{rst_n == 1'b1;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
        
    endclass //className extends superClass

endpackage