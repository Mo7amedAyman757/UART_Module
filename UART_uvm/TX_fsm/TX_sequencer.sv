package TX_sequencer_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import TX_seqitem_pkg::*;

    class TX_sequencer extends uvm_sequencer#(TX_seqitem);
        `uvm_component_utils(TX_sequencer)

        function new(string name = "TX_sequencer", uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

    endclass //className extends superClass

endpackage