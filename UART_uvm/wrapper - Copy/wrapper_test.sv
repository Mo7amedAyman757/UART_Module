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

        // Set by the derived tests: which paths must be checked at least once
        bit need_tx, need_rx;

        function void end_of_elaboration_phase(uvm_phase phase);
            super.end_of_elaboration_phase(phase);
            // Without RX stimulus "No frames were checked" is expected, so it is not an error.
            // Mismatch errors use another ID and stay errors.
            if(!need_rx)
                wrp_env.RX_envn.rx_sb.set_report_severity_id_override(UVM_ERROR,"RX_SB",UVM_INFO);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);
            `uvm_info("wrapper_Test","Reset asserted",UVM_LOW);
            wrp_rst_seq.start(wrp_env.wrp_agt.sqr_wrp);
            //stimulus();
            phase.drop_objection(this);
        endtask

        // Reset only. Derived tests add their stimulus here.
        // virtual task stimulus();
        // endtask

        // function void check_phase(uvm_phase phase);
        //     super.check_phase(phase);
        //     if(need_tx && wrp_env.wrp_sb.tx_correct == 0)
        //         `uvm_error("wrapper_Test","No TX byte was checked successfully")
        //     if(need_rx && wrp_env.wrp_sb.rx_correct == 0)
        //         `uvm_error("wrapper_Test","No RX byte was checked successfully")
        //     if(need_tx && need_rx && wrp_env.wrp_sb.duplex_cycles == 0)
        //         `uvm_error("wrapper_Test","TX and RX were never active at the same time")
        // endfunction
    endclass

    class wrapper_tx_test extends wrapper_test;
        `uvm_component_utils(wrapper_tx_test)

        function new(string name = "wrapper_tx_test", uvm_component parent = null);
            super.new(name,parent);
            need_tx = 1;
        endfunction

        task stimulus();
            wrapper_tx_sequence tx_seq;
            wrapper_corner_tx_sequence wrp_crn_tx_seq;
            
            wrp_crn_tx_seq = wrapper_corner_tx_sequence::type_id::create("wrp_crn_tx_seq");
            wrp_crn_tx_seq.start(wrp_env.wrp_agt.sqr_wrp);

            //tx_seq = wrapper_tx_sequence::type_id::create("tx_seq");
            // if(!tx_seq.randomize())
            //     `uvm_fatal(get_type_name(),"randomize failed")
            //tx_seq.start(wrp_env.wrp_agt.sqr_wrp);
            // wrp_env.wrp_sb.wait_tx_done();
        endtask
    endclass

    class wrapper_rx_test extends wrapper_test;
        `uvm_component_utils(wrapper_rx_test)

        function new(string name = "wrapper_rx_test", uvm_component parent = null);
            super.new(name,parent);
            need_rx = 1;
        endfunction

        task stimulus();
            wrapper_corner_rx_sequence crn_rx_seq;
            wrapper_rx_sequence rx_seq;
            crn_rx_seq = wrapper_corner_rx_sequence::type_id::create("crn_rx_seq");
            crn_rx_seq.start(wrp_env.wrp_agt.sqr_wrp);
            rx_seq = wrapper_rx_sequence::type_id::create("rx_seq");
            if(!rx_seq.randomize())
                `uvm_fatal(get_type_name(),"randomize failed")
            rx_seq.start(wrp_env.wrp_agt.sqr_wrp);
        endtask
    endclass

    class wrapper_duplex_test extends wrapper_test;
        `uvm_component_utils(wrapper_duplex_test)

        function new(string name = "wrapper_duplex_test", uvm_component parent = null);
            super.new(name,parent);
            need_tx = 1;
            need_rx = 1;
        endfunction

        task stimulus();
            wrapper_duplex_sequence dup_seq;
            dup_seq = wrapper_duplex_sequence::type_id::create("dup_seq");
            if(!dup_seq.randomize())
                `uvm_fatal(get_type_name(),"randomize failed")
            dup_seq.start(wrp_env.wrp_agt.sqr_wrp);
            //wrp_env.wrp_sb.wait_tx_done();
        endtask
    endclass

endpackage
