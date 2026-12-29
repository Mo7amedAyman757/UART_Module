package RX_agent_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_config_pkg::*;
import RX_sequencer_pkg::*;
import RX_driver_pkg::*;
import RX_monitor_pkg::*;
import RX_seqitem_pkg::*;

    class RX_agent extends uvm_agent;
      `uvm_component_utils(RX_agent)

        RX_config rx_cfg;
        RX_sequencer rx_sqr;
        RX_driver rx_drv;
        RX_monitor rx_mon;
        uvm_analysis_port #(RX_seqitem) agt_ap;
        uvm_analysis_port #(RX_seqitem) agt_drv_ap;

        function new(string name = "RX_agent",uvm_component parent = null);
            super.new(name,parent); 
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            
            if(!uvm_config_db#(RX_config)::get(this,"","RX_CFG",rx_cfg))
                `uvm_fatal("TX_agent--> build phase","Unable to get configuration object");

            if(get_is_active() == UVM_ACTIVE) begin
                rx_sqr = RX_sequencer::type_id::create("rx_sqr",this);
                rx_drv = RX_driver::type_id::create("rx_drv",this);
                agt_drv_ap = new("agt_drv_ap",this);
            end
            
            rx_mon = RX_monitor::type_id::create("rx_mon",this);
            agt_ap = new("agt_ap",this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);

            if(get_is_active() == UVM_ACTIVE) begin
                rx_drv.drv_rxvif = rx_cfg.RX_vif;
                rx_drv.seq_item_port.connect(rx_sqr.seq_item_export);
                //rx_drv.drv_ap.connect(agt_drv_ap);
                `uvm_info(get_name(), "This is ACTIVE agent", UVM_LOW);
            end
            else 
                `uvm_info(get_name(), "This is Passive agent", UVM_LOW);
            rx_mon.mon_rxvif = rx_cfg.RX_vif;
            rx_mon.mon_ap.connect(agt_ap);
            
        endfunction

    endclass : RX_agent

endpackage