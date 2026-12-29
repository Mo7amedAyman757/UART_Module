package RX_sequencer_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_seqitem_pkg::*;

    class RX_sequencer extends uvm_sequencer#(RX_seqitem);
        `uvm_component_utils(RX_sequencer)

        function new(string name = "RX_sequencer",uvm_component parent = null);
            super.new(name,parent); 
        endfunction

    endclass

endpackage