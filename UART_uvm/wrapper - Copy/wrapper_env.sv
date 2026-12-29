package wrapper_env_pkg;
import uvm_pkg::*;
import baudrate_env_pkg::*;
import RX_env_pkg::*;
import FIFO_env_pkg::*;
import TX_env_pkg::*;
import wrapper_agent_pkg::*;
import wrapper_coverage_pkg::*;
import wrapper_scoreboard_pkg::*;
`include "uvm_macros.svh"
   
    class wrapper_env extends uvm_env;
        `uvm_component_utils(wrapper_env)
        
        // env for submodules
        baudrate_env baud_envn;
        FIFO_env fifo_tx_envn;
        FIFO_env fifo_rx_envn;
        RX_env RX_envn;
        TX_env TX_envn;

        wrapper_coverage wrp_cov;
        wrapper_scoreboard wrp_sb;
        wrapper_agent wrp_agt;

        function new(string name = "wrapper_env", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            baud_envn = baudrate_env::type_id::create("baud_envn",this);
            fifo_tx_envn = FIFO_env::type_id::create("fifo_tx_envn",this);
            fifo_rx_envn = FIFO_env::type_id::create("fifo_rx_envn",this);
            RX_envn = RX_env::type_id::create("RX_envn",this);
            TX_envn = TX_env::type_id::create("TX_envn",this);

            wrp_cov = wrapper_coverage::type_id::create("wrp_cov",this);
            wrp_sb = wrapper_scoreboard::type_id::create("wrp_sb",this);
            wrp_agt = wrapper_agent::type_id::create("wrp_agt",this);
            
            set_config_int("wrp_agt","is_active",UVM_ACTIVE);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            wrp_agt.agt_ap.connect(wrp_cov.cov_export);
            wrp_agt.agt_ap.connect(wrp_sb.sb_export);
        endfunction

    endclass

endpackage