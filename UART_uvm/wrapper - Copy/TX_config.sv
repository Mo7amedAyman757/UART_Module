package TX_config_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"

    class TX_config extends uvm_object;
        `uvm_object_utils(TX_config)
        
        virtual TX_if TX_vif;
        uvm_active_passive_enum is_active;

        function new(string name = "TX_config");
            super.new(name);
        endfunction
    endclass

endpackage