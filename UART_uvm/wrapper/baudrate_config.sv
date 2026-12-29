package baudrate_config_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"

    class baudrate_config extends uvm_object;
        `uvm_object_utils(baudrate_config)

        virtual baudrate_if BRate_vif;

        uvm_active_passive_enum is_active;

        function new(string name = "baudrate_config");
            super.new(name ); 
        endfunction
    endclass
    
endpackage