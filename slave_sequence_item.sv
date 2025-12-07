class slave_sequence_item extends uvm_sequence_item;
    `uvm_object_utils (slave_sequence_item);
    rand logic tready;

    //переопредление конструктора
    function new(string name = "");
      super.new(name);
   endfunction

   //общих constrant нет
endclass