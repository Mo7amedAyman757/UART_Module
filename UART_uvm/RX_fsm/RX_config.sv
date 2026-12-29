package RX_config_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"

    class RX_config extends uvm_object;
        `uvm_object_utils(RX_config)

        virtual RX_if RX_vif;
        
        function new(string name = "RX_config");
            super.new(name); 
        endfunction

    endclass

endpackage