package TX_env_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"  
import TX_coverage_pkg::*;
import TX_scoreboard_pkg::*;
import TX_agent_pkg::*;

    class TX_env extends uvm_env;
        `uvm_component_utils(TX_env)

        TX_coverage tx_cov;
        TX_scoreboard tx_sb;
        TX_agent tx_agt;

        function new(string name = "TX_env", uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            
            tx_cov = TX_coverage::type_id::create("tx_cov",this);
            tx_sb = TX_scoreboard::type_id::create("tx_sb",this);
            tx_agt = TX_agent::type_id::create("tx_agt",this);

            set_config_int("tx_agt","is_active",UVM_PASSIVE);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            
            tx_agt.agt_ap.connect(tx_cov.cov_export);
            tx_agt.agt_ap.connect(tx_sb.sb_export);

        endfunction

    endclass //className extends superClass
endpackage