package baudrate_sequencer_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_seqitem_pkg::*;

    class baudrate_sequencer extends uvm_sequencer#(baudrate_seqitem);
        `uvm_component_utils(baudrate_sequencer)

        function new(string name = "baudrate_sequencer", uvm_component parent = null);
            super.new(name,parent);
        endfunction
    endclass

endpackage