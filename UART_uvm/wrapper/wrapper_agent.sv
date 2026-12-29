package wrapper_agent_pkg;
import uvm_pkg::*;
import wrapper_driver_pkg::*;
import wrapper_sequencer_pkg::*;
import wrapper_monitor_pkg::*;
import wrapper_seqitem_pkg::*;
import wrapper_config_pkg::*;
`include "uvm_macros.svh"
   
   class wrapper_agent extends uvm_agent;
        `uvm_component_utils(wrapper_agent)
        
        wrapper_config wrp_cfg;
        wrapper_driver drv_wrp;
        wrapper_sequencer sqr_wrp;
        wrapper_monitor mon_wrp;

        uvm_analysis_port#(wrapper_seqitem) agt_ap;

        function new(string name = "wrapper_agent", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            // get configuration

            if(!uvm_config_db#(wrapper_config)::get(this,"","CFG_WRP",wrp_cfg))
                `uvm_fatal("Wrapper_agent--> build phase","Unable to get configuration object");

            if(get_is_active() == UVM_ACTIVE) begin
                drv_wrp = wrapper_driver::type_id::create("drv_wrp",this);
                sqr_wrp = wrapper_sequencer::type_id::create("sqr_wrp",this);
            end

            mon_wrp = wrapper_monitor::type_id::create("mon_wrp",this);
            agt_ap = new("agt_ap",this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);

            if(get_is_active() == UVM_ACTIVE) begin
                drv_wrp.seq_item_port.connect(sqr_wrp.seq_item_export);
                drv_wrp.drv_wrp_vif = wrp_cfg.wrapper_vif;
                `uvm_info(get_name(), "This is Active agent", UVM_LOW); 
            end
            else 
                `uvm_info(get_name(), "This is Passive agent", UVM_LOW);

                mon_wrp.mon_wrp_vif = wrp_cfg.wrapper_vif;
                mon_wrp.mon_ap.connect(agt_ap);
        endfunction

   endclass
    
endpackage