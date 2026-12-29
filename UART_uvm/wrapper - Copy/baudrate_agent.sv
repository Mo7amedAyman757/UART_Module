package baudrate_agent_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_driver_pkg::*;
import baudrate_monitor_pkg::*;
import baudrate_sequencer_pkg::*;
import baudrate_seqitem_pkg::*;
import baudrate_config_pkg::*;

    class baudrate_agent extends uvm_agent;
        `uvm_component_utils(baudrate_agent)
        
        baudrate_driver drv;// drv
        baudrate_monitor mon;// mon
        baudrate_sequencer sqr;// sequencer
        uvm_analysis_port #(baudrate_seqitem) agt_ap;// agent analysis port
        baudrate_config brate_cfg;// config

        function new(string name = "baudrate_agent",  uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            // get config from config_db
            if(!uvm_config_db#(baudrate_config)::get(this,"*","BRATE_CFG",brate_cfg))
                `uvm_fatal("AGENT--> build_phase", "Failed to get config from config_db")

            if(get_is_active() == UVM_ACTIVE) begin
                drv = baudrate_driver::type_id::create("drv",this);
                sqr = baudrate_sequencer::type_id::create("sqr",this);
            end

            mon = baudrate_monitor::type_id::create("mon",this);
            agt_ap = new("agt_ap",this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if(get_is_active() == UVM_ACTIVE) begin
                drv.drv_if = brate_cfg.BRate_vif;
                drv.seq_item_port.connect(sqr.seq_item_export);       
                `uvm_info(get_name(), "This is Active agent", UVM_LOW); 
            end
            else
                `uvm_info(get_name(), "This is Passive agent", UVM_LOW);
            mon.mon_if = brate_cfg.BRate_vif;
            mon.mon_ap.connect(agt_ap);
            
        endfunction

    endclass //className extends superClass

endpackage  