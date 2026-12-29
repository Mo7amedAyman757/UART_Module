package TX_agent_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"  
import TX_driver_pkg::*;
import TX_monitor_pkg::*;
import TX_sequencer_pkg::*;
import TX_config_pkg::*;
import TX_seqitem_pkg::*;

    class TX_agent extends uvm_agent;
        `uvm_component_utils(TX_agent)

        TX_config tx_cfg;
        TX_driver tx_drv;
        TX_monitor tx_mon;
        TX_sequencer tx_sqr;
        uvm_analysis_port #(TX_seqitem) agt_ap;

        function new(string name = "TX_agent", uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            // get the configuration
            if(!uvm_config_db#(TX_config)::get(this,"*","TX_CFG",tx_cfg))
                `uvm_fatal("TX_agent--> build phase","Unable to get configuration object");

            if (get_is_active() == UVM_ACTIVE) begin
                tx_sqr = TX_sequencer::type_id::create("tx_sqr",this);
                tx_drv = TX_driver::type_id::create("tx_drv",this);
            end
            
            tx_mon = TX_monitor::type_id::create("tx_mon",this);
            agt_ap = new("agt_ap", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if (get_is_active() == UVM_ACTIVE) begin
                tx_drv.drv_txif = tx_cfg.TX_vif;
                tx_drv.seq_item_port.connect(tx_sqr.seq_item_export);
                `uvm_info(get_name(), "This is Active agent", UVM_LOW); 
            end
            else 
                `uvm_info(get_name(), "This is Passive agent", UVM_LOW);
                
            tx_mon.mon_txif = tx_cfg.TX_vif;
            tx_mon.mon_ap.connect(agt_ap);
        endfunction

    endclass //className extends superClass
endpackage