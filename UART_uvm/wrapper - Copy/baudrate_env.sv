package baudrate_env_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_agent_pkg::*;
import baudrate_scoreboard_pkg::*;
import baudrate_coverage_pkg::*;

    class baudrate_env extends uvm_env;
        `uvm_component_utils(baudrate_env)

        baudrate_scoreboard sb;
        baudrate_coverage cov;
        baudrate_agent agt;

       function new(string name = "baudrate_env",  uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sb = baudrate_scoreboard::type_id::create("sb",this);
            cov = baudrate_coverage::type_id::create("cov",this);
            agt = baudrate_agent::type_id::create("agt",this);

            set_config_int("agt","is_active",UVM_PASSIVE);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
        endfunction

    endclass //baudrate_env extends superClass    
endpackage