package baudrate_test_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_env_pkg::*;
import baudrate_config_pkg::*;
import baudrate_sequence_pkg::*;

    class baudrate_test extends uvm_test;
        `uvm_component_utils(baudrate_test)

        virtual baudrate_if brate_vif;
        baudrate_env env;// env
        baudrate_config brate_cfg;// cfg
        baudrate_reset_sequence rst_seq; // rst_seq
        baudrate_main_sequence main_seq; // main_seq

       function new(string name = "baudrate_test",  uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            
            env = baudrate_env::type_id::create("env",this);
            brate_cfg = baudrate_config::type_id::create("brate_cfg");
            rst_seq = baudrate_reset_sequence::type_id::create("rst_seq");
            main_seq = baudrate_main_sequence::type_id::create("main_seq");

            if(!uvm_config_db#(virtual baudrate_if)::get(this,"","BRATE_VIF",brate_cfg.BRate_vif))
                `uvm_fatal("TEST--> build_phase","unable to get the virtual interface from configuration");

            uvm_config_db#(baudrate_config)::set(this,"*","BRATE_CFG",brate_cfg);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);

            phase.raise_objection(this);  

            `uvm_info("TEST--> run_phase","RESET asserted", UVM_LOW)
            rst_seq.start(env.agt.sqr);
            `uvm_info("TEST--> run_phase","RESET deasserted", UVM_LOW)

            `uvm_info("TEST--> run_phase","Stimulus Generation started", UVM_LOW)
            main_seq.start(env.agt.sqr);
            `uvm_info("TEST--> run_phase","Stimulus Generation ended", UVM_LOW)

            phase.drop_objection(this);     
        endtask

    endclass //baudrate_env extends superClass    
endpackage