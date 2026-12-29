package RX_test_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_sequence_pkg::*;
import RX_config_pkg::*;
import RX_env_pkg::*;

    class RX_test extends uvm_test;
        `uvm_component_utils(RX_test)

        RX_config RX_cfg;
        RX_env rx_envn;
        RX_reset_sequence RX_reset_seq;
        RX_main_sequence RX_main_seq;
        RX_corner_sequence RX_corner_seq;

        virtual RX_if RX_vif;

        function new(string name = "RX_test", uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            
            RX_cfg = RX_config::type_id::create("RX_cfg");
            rx_envn = RX_env::type_id::create("rx_envn",this);
            RX_reset_seq = RX_reset_sequence::type_id::create("RX_reset_seq");
            RX_main_seq = RX_main_sequence::type_id::create("RX_main_seq");
            RX_corner_seq = RX_corner_sequence::type_id::create("RX_corner_seq");

            if(!uvm_config_db#(virtual RX_if)::get(this,"","RX_VIF",RX_cfg.RX_vif))
                `uvm_fatal("TX_Test--> build phase","Unable to get configuration object");

            uvm_config_db#(RX_config)::set(this,"*","RX_CFG",RX_cfg);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);

            phase.raise_objection(this);

            `uvm_info("RX_test", "Reset", UVM_LOW)
            RX_reset_seq.start(rx_envn.rx_agt.rx_sqr);
         
            `uvm_info("RX_test", "Corner-case frames", UVM_LOW)
            RX_corner_seq.start(rx_envn.rx_agt.rx_sqr);

            `uvm_info("RX_test", "Random frames", UVM_LOW)
            if (!RX_main_seq.randomize()) `uvm_fatal("RX_test", "randomize failed")
            RX_main_seq.start(rx_envn.rx_agt.rx_sqr);
            
            // every frame's stop bit has been driven, so the monitor has already
            // sent the last item; a short drain is enough.
            repeat (20) @(posedge RX_cfg.RX_vif.clk);

            phase.drop_objection(this);
        endtask
    endclass //className extends superClass
endpackage