package FIFO_test_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_env_pkg::*;
import FIFO_sequence_pkg::*;
import FIFO_config_pkg::*;

    class FIFO_test extends uvm_test;
        `uvm_component_utils(FIFO_test)

        FIFO_env env;
        FIFO_reset_sequence rst_seq;
        FIFO_main_sequence main_seq;
        FIFO_read_sequence read_seq;
        FIFO_write_sequence write_seq;
        FIFO_config fifo_cfg;
        virtual fifo_if fifo_vif;

        function new(string name = "FIFO_test", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            
            env = FIFO_env::type_id::create("env",this);
            rst_seq = FIFO_reset_sequence::type_id::create("rst_seq");
            main_seq = FIFO_main_sequence::type_id::create("main_seq");
            read_seq = FIFO_read_sequence::type_id::create("read_seq");
            write_seq = FIFO_write_sequence::type_id::create("write_seq");
            fifo_cfg = FIFO_config::type_id::create("fifo_cfg");

            if(!uvm_config_db#(virtual fifo_if)::get(this,"","FIFO_IF",fifo_cfg.fifo_vif))
                `uvm_fatal("Test--> build_phase","Unable to get virtual interface from configuration")
                
            uvm_config_db#(FIFO_config)::set(this,"*","FIFOCFG",fifo_cfg);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);

            `uvm_info("run_phase","Reset asserted", UVM_LOW)
            rst_seq.start(env.agt.sqr);
            `uvm_info("run_phase","Reset Deasserted", UVM_LOW)

            `uvm_info("run_phase","Write Stimulus started", UVM_LOW)
            write_seq.start(env.agt.sqr);
            `uvm_info("run_phase","Write Stimulus ended", UVM_LOW)

            `uvm_info("run_phase","Read Stimulus started", UVM_LOW)
            read_seq.start(env.agt.sqr);
            `uvm_info("run_phase","Read Stimulus ended", UVM_LOW)   

            `uvm_info("run_phase","Main Stimulus started", UVM_LOW)
            main_seq.start(env.agt.sqr);
            `uvm_info("run_phase","Main Stimulus ended", UVM_LOW)

            phase.drop_objection(this);
        endtask

    endclass

endpackage  