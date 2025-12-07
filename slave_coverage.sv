class slave_coverage extends uvm_subscriber #(slave_sequence_item);
    slave_sequence_item its;
    `uvm_component_utils(slave_coverage);

    covergroup cg1;
        cp1: coverpoint its.tready{
            bins b1[2] = {0, 1};
            bins b2 = (1'b0[ *30]);
        }
    endgroup

    function new (string name, uvm_component parent);
      super.new(name,parent);
      cg1 = new();
   endfunction

   function void write (slave_sequence_item t);
        its = t;
        cg1.sample();
    endfunction

endclass
