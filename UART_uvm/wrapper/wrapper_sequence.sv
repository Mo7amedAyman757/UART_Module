package wrapper_sequence_pkg;
import uvm_pkg::*;
import wrapper_seqitem_pkg::*;
`include "uvm_macros.svh"
   
   class wrapper_reset_sequence extends uvm_sequence#(wrapper_seqitem);
        `uvm_object_utils(wrapper_reset_sequence)
        
        wrapper_seqitem seqitem;

        function new(string name = "wrapper_reset_sequence");
            super.new(name);
        endfunction

        task body;
            seqitem = wrapper_seqitem::type_id::create("seqitem");
            start_item(seqitem);
            if(!seqitem.randomize() with {rst_n == 1'b0;})
                `uvm_fatal(get_type_name(),"randomize failed")
            finish_item(seqitem);
        endtask
    endclass

    class wrapper_corner_tx_sequence extends uvm_sequence#(wrapper_seqitem);
        `uvm_object_utils(wrapper_corner_tx_sequence)
        
        wrapper_seqitem seqitem;

        bit [7:0] patterns[] = '{8'h55, 8'h00, 8'hFF, 8'hAA, 8'h01, 8'h80, 8'h02, 8'h7F};

        function new(string name = "wrapper_corner_tx_sequence");
            super.new(name);
        endfunction

        task body;
            foreach(patterns[i]) begin
                seqitem = wrapper_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with {rst_n == 1'b1; baud_en == 1'b1; wr_uart == 1'b1; w_data == local::patterns[i];
                                                rx_send == 1'b0; rd_uart == 1'b0;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
    endclass

    // Together with the corner sequence: more frames than the TX FIFO holds, so tx_full is reached
    class wrapper_tx_sequence extends uvm_sequence#(wrapper_seqitem);
        `uvm_object_utils(wrapper_tx_sequence)
        
        wrapper_seqitem seqitem;

        rand int unsigned num_frames;

        constraint frame_cst {num_frames inside {[20:50]};}

        function new(string name = "wrapper_tx_sequence");
            super.new(name);
        endfunction

        task body;
            repeat(num_frames) begin
                seqitem = wrapper_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with {rst_n == 1'b1; baud_en == 1'b1; wr_uart == 1'b1; rx_send == 1'b0; rd_uart == 1'b0;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
    endclass

    class wrapper_corner_rx_sequence extends uvm_sequence#(wrapper_seqitem);
        `uvm_object_utils(wrapper_corner_rx_sequence)
        
        wrapper_seqitem seqitem;

        bit [7:0] patterns[] = '{8'h55, 8'h00, 8'hFF, 8'hAA, 8'h01, 8'h80, 8'h02, 8'h7F};

        function new(string name = "wrapper_corner_rx_sequence");
            super.new(name);
        endfunction

        task body;
            foreach(patterns[i]) begin
                seqitem = wrapper_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with {rst_n == 1'b1; baud_en == 1'b1; wr_uart == 1'b0; rx_send == 1'b1; rx_data == local::patterns[i];})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
    endclass

    // Fills the RX FIFO (8 bytes) before reading it, so rx_full is reached
    class wrapper_rx_sequence extends uvm_sequence#(wrapper_seqitem);
        `uvm_object_utils(wrapper_rx_sequence)
        
        wrapper_seqitem seqitem;

        function new(string name = "wrapper_rx_sequence");
            super.new(name);
        endfunction

        task body;
            repeat(8) begin
                seqitem = wrapper_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with {rst_n == 1'b1; baud_en == 1'b1; wr_uart == 1'b0; rx_send == 1'b0; rd_uart == 1'b1;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
            repeat(8) begin
                seqitem = wrapper_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with {rst_n == 1'b1; baud_en == 1'b1; wr_uart == 1'b0; rx_send == 1'b1; rd_uart == 1'b0;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
    endclass

    // Every item writes a TX byte and sends an RX frame at the same time
    class wrapper_duplex_sequence extends uvm_sequence#(wrapper_seqitem);
        `uvm_object_utils(wrapper_duplex_sequence)
        
        wrapper_seqitem seqitem;

        rand int unsigned num_frames;

        constraint frame_cst {num_frames inside {[12:16]};}

        function new(string name = "wrapper_duplex_sequence");
            super.new(name);
        endfunction

        task body;
            repeat(num_frames) begin
                seqitem = wrapper_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with {rst_n == 1'b1; baud_en == 1'b1; wr_uart == 1'b1; rx_send == 1'b1; rd_uart == 1'b1;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
    endclass

    class wrapper_random_sequence extends uvm_sequence#(wrapper_seqitem);
        `uvm_object_utils(wrapper_random_sequence)
        
        wrapper_seqitem seqitem;

        rand int unsigned num_frames;

        constraint frame_cst {num_frames inside {[100:200]};}

        function new(string name = "wrapper_random_sequence");
            super.new(name);
        endfunction

        task body;
            repeat(num_frames) begin
                seqitem = wrapper_seqitem::type_id::create("seqitem");
                start_item(seqitem);
                if(!seqitem.randomize() with {rst_n == 1'b1; baud_en == 1'b1;})
                    `uvm_fatal(get_type_name(),"randomize failed")
                finish_item(seqitem);
            end
        endtask
    endclass

endpackage