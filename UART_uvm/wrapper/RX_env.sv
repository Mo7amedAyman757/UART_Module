package RX_env_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_agent_pkg::*;
import RX_scoreboard_pkg::*;
import RX_coverage_pkg::*;

    class RX_env extends uvm_env;
        `uvm_component_utils(RX_env)
        
        RX_agent rx_agt;
        RX_scoreboard rx_sb;
        RX_coverage rx_cov;

        function new(string name = "RX_env",uvm_component parent = null);
            super.new(name,parent); 
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            rx_agt = RX_agent::type_id::create("rx_agt",this);
            rx_sb = RX_scoreboard::type_id::create("rx_sb",this);
            rx_cov = RX_coverage::type_id::create("rx_cov",this);
            
            set_config_int("rx_agt","is_active",UVM_PASSIVE);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            rx_agt.agt_ap.connect(rx_sb.sb_export);
            //rx_agt.agt_drv_ap.connect(rx_sb.exp_export);
            rx_agt.agt_ap.connect(rx_cov.cov_export);
        endfunction

    endclass
endpackage