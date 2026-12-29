package TX_test_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"  
import TX_env_pkg::*;
import TX_sequence_pkg::*;
import TX_config_pkg::*;

    class TX_test extends uvm_test;
        `uvm_component_utils(TX_test)

        TX_env tx_envn;
        TX_config tx_cfg;
        TX_reset_sequence tx_rst;
        TX_frame_sequence tx_frm;
        TX_random_sequence tx_rdm;

        virtual TX_if tx_vif;

        function new(string name = "TX_test", uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            
            tx_envn = TX_env::type_id::create("tx_envn",this);
            tx_rst = TX_reset_sequence::type_id::create("tx_rst");
            tx_cfg = TX_config::type_id::create("tx_cfg");
            tx_frm = TX_frame_sequence::type_id::create("tx_frm");
            tx_rdm = TX_random_sequence::type_id::create("tx_rdm");

            if(!uvm_config_db#(virtual TX_if)::get(this,"","TX_VIF",tx_cfg.TX_vif))
                `uvm_fatal("TX_test--> build phase","Unable to get the virtual interface from configuration");

            tx_vif = tx_cfg.TX_vif;
            uvm_config_db#(TX_config)::set(this,"*","TX_CFG",tx_cfg);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            
            phase.raise_objection(this);

            `uvm_info("TX_test--> run phase","Reset Asserted",UVM_LOW)
            tx_rst.start(tx_envn.tx_agt.tx_sqr);
            `uvm_info("TX_test--> run phase","Reset Dasserted",UVM_LOW)

            `uvm_info("TX_test--> run phase","Frame Data",UVM_LOW)
            tx_frm.start(tx_envn.tx_agt.tx_sqr);

            `uvm_info("TX_test--> run phase","Random Frame Data",UVM_LOW)
            if (!tx_rdm.randomize()) `uvm_fatal("RX_test", "randomize failed")
            tx_rdm.start(tx_envn.tx_agt.tx_sqr);

            repeat (20) @(posedge tx_cfg.TX_vif.clk);
            phase.drop_objection(this);
        endtask

    endclass //className extends superClass
endpackage