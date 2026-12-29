package wrapper_test_pkg;
import uvm_pkg::*;
import wrapper_env_pkg::*;
import wrapper_config_pkg::*;
import TX_config_pkg::*;
import RX_config_pkg::*;
import baudrate_config_pkg::*;
import FIFO_config_pkg::*;
import wrapper_sequence_pkg::*;
`include "uvm_macros.svh"
   
    class wrapper_test extends uvm_test;
        `uvm_component_utils(wrapper_test)
        
        wrapper_env wrp_env;

        wrapper_config wrp_cfg;
        TX_config tx_cfg;
        RX_config rx_cfg;
        baudrate_config br_cfg;
        FIFO_config fifo_tx_cfg;
        FIFO_config fifo_rx_cfg;

        wrapper_reset_sequence wrp_rst_seq;
        wrapper_corner_tx_sequence wrp_crn_seq;
        wrapper_tx_sequence wrp_tx_seq;
        wrapper_corner_rx_sequence wrp_crn_rx_seq;
        wrapper_rx_sequence wrp_rx_seq;
        wrapper_duplex_sequence wrp_dup_seq;
        wrapper_random_sequence wrp_rdm_seq;

        function new(string name = "wrapper_test", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            wrp_env = wrapper_env::type_id::create("wrp_env",this);

            wrp_cfg = wrapper_config::type_id::create("wrp_cfg");
            tx_cfg = TX_config::type_id::create("tx_cfg");
            rx_cfg = RX_config::type_id::create("rx_cfg");
            br_cfg = baudrate_config::type_id::create("br_cfg");
            fifo_tx_cfg = FIFO_config::type_id::create("fifo_tx_cfg");
            fifo_rx_cfg = FIFO_config::type_id::create("fifo_rx_cfg");

            wrp_rst_seq = wrapper_reset_sequence::type_id::create("wrp_rst_seq");
            wrp_crn_seq = wrapper_corner_tx_sequence::type_id::create("wrp_crn_seq");
            wrp_tx_seq = wrapper_tx_sequence::type_id::create("wrp_tx_seq");
            wrp_crn_rx_seq = wrapper_corner_rx_sequence::type_id::create("wrp_crn_rx_seq");
            wrp_rx_seq = wrapper_rx_sequence::type_id::create("wrp_rx_seq");
            wrp_dup_seq = wrapper_duplex_sequence::type_id::create("wrp_dup_seq");
            wrp_rdm_seq = wrapper_random_sequence::type_id::create("wrp_rdm_seq");

            if(!uvm_config_db#(virtual wrapper_if)::get(this,"","WRAPPER_VIF",wrp_cfg.wrapper_vif))
                `uvm_fatal("Wrapper_TEST--> build phase","Unable to get virtaul interface of wrapper")
            
            uvm_config_db#(wrapper_config)::set(this,"*","CFG_WRP",wrp_cfg);
            
            if(!uvm_config_db#(virtual baudrate_if)::get(this,"","BRATE_VIF",br_cfg.BRate_vif))
                `uvm_fatal("Wrapper_TEST--> build phase","Unable to get virtaul interface of baudrate")

            uvm_config_db#(baudrate_config)::set(this,"wrp_env.baud_envn.*","BRATE_CFG",br_cfg);

            if(!uvm_config_db#(virtual TX_if)::get(this,"","TX_VIF",tx_cfg.TX_vif))
                `uvm_fatal("Wrapper_TEST--> build phase","Unable to get virtaul interface of TX")

            uvm_config_db#(TX_config)::set(this,"wrp_env.TX_envn.*","TX_CFG",tx_cfg);

            if(!uvm_config_db#(virtual RX_if)::get(this,"","RX_VIF",rx_cfg.RX_vif))
                `uvm_fatal("Wrapper_TEST--> build phase","Unable to get virtaul interface of RX")

            uvm_config_db#(RX_config)::set(this,"wrp_env.RX_envn.*","RX_CFG",rx_cfg);

            if(!uvm_config_db#(virtual fifo_if)::get(this,"","TX_FIFO_VIF",fifo_tx_cfg.fifo_vif))
                `uvm_fatal("Wrapper_TEST--> build phase","Unable to get virtaul interface of fifo_tx")

            uvm_config_db#(FIFO_config)::set(this,"wrp_env.fifo_tx_envn.*","FIFOCFG",fifo_tx_cfg);

            if(!uvm_config_db#(virtual fifo_if)::get(this,"","RX_FIFO_VIF",fifo_rx_cfg.fifo_vif))
                `uvm_fatal("Wrapper_TEST--> build phase","Unable to get virtaul interface of fifo_rx")
            
            uvm_config_db#(FIFO_config)::set(this,"wrp_env.fifo_rx_envn.*","FIFOCFG",fifo_rx_cfg);
        endfunction

        // wait until the TX FIFO is drained and the last frame has been sent
        task wait_tx_done();
            int unsigned frame_clks;
            // longer than one 10-bit UART frame
            frame_clks = 10 * (wrp_cfg.wrapper_vif.CLK_FREQ / wrp_cfg.wrapper_vif.BAUD_RATE);

            wait (fifo_tx_cfg.fifo_vif.empty);
            // the last tx_done_tick may already be over (duplex), so don't wait for it forever
            fork : last_frame
                do @(posedge wrp_cfg.wrapper_vif.clk);
                while (!wrp_cfg.wrapper_vif.tx_done_tick);
                repeat (frame_clks) @(posedge wrp_cfg.wrapper_vif.clk);
            join_any
            disable last_frame;
        endtask

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);
            `uvm_info("wrapper_Test","Reset asserted",UVM_LOW);
            wrp_rst_seq.start(wrp_env.wrp_agt.sqr_wrp);
            //stimulus();
            `uvm_info("wrapper_Test","TX Corner cases are being tested",UVM_LOW);
            wrp_crn_seq.start(wrp_env.wrp_agt.sqr_wrp);
            wait_tx_done();

            `uvm_info("wrapper_Test","RX Corner cases are being tested",UVM_LOW);
            wrp_crn_rx_seq.start(wrp_env.wrp_agt.sqr_wrp);

            `uvm_info("wrapper_Test","RX Corner cases are being tested",UVM_LOW);
            wrp_rx_seq.start(wrp_env.wrp_agt.sqr_wrp);

            `uvm_info("wrapper_Test","Full duplex is being tested",UVM_LOW);
            if(!wrp_dup_seq.randomize())
                `uvm_fatal("wrapper_Test","wrp_dup_seq randomize failed")
            wrp_dup_seq.start(wrp_env.wrp_agt.sqr_wrp);
            wait_tx_done();

            `uvm_info("wrapper_Test","Random tests are being tested",UVM_LOW);
            if(!wrp_rdm_seq.randomize())
                `uvm_fatal("wrapper_Test","wrp_rdm_seq randomize failed")
            wrp_rdm_seq.start(wrp_env.wrp_agt.sqr_wrp);
            wait_tx_done();

            `uvm_info("wrapper_Test","Random TX tests are being tested",UVM_LOW);
            if(!wrp_tx_seq.randomize())
                `uvm_fatal("wrapper_Test","wrp_tx_seq randomize failed")
            wrp_tx_seq.start(wrp_env.wrp_agt.sqr_wrp);
            wait_tx_done();

            phase.drop_objection(this);
        endtask
    endclass

endpackage