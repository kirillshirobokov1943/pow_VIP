class slave_sequence_simple extends uvm_sequence #(slave_sequence_item);
    `uvm_object_utils(slave_sequence_simple);

    function new(string name = "slave");
      super.new(name);
   endfunction

   task body ();  //т.к. есть ожидание - динамический процесс => task
        slave_sequence_item cmd;
        cmd = slave_sequence_item::type_id::create ("cmd");
        //ready всегда в 1
        forever begin
            start_item(cmd);
            cmd.tready = 1;
            finish_item(cmd);
        end
   endtask

endclass

class slave_sequence_random extends slave_sequence_simple;
    `uvm_object_utils(slave_sequence_random);

    function new(string name = "slave");
      super.new(name);
   endfunction
 
   task body ();  //т.к. есть ожидание - динамический процесс => task
        slave_sequence_item cmd;
        cmd = slave_sequence_item::type_id::create ("cmd");
        //ready всегда в 1
        forever begin
            start_item(cmd);
            cmd.randomize();
            finish_item(cmd);
        end
   endtask

endclass

class slave_sequecne_not_ready extends slave_sequence_random;
    `uvm_object_utils(slave_sequecne_not_ready);

    function new(string name = "slave");
      super.new(name);
   endfunction

    task body ();  
        slave_sequence_item cmd;
        cmd = slave_sequence_item::type_id::create("cmd");
        //2 раза за тест slave не гоов 30 тактов
        repeat (2) begin
            repeat (100) begin
                start_item(cmd);
                cmd.randomize();
                finish_item(cmd);
            end
            repeat (30) begin
                start_item(cmd);
                cmd.tready = 0;
                finish_item(cmd);
            end
        end
        forever begin
            start_item(cmd);
            cmd.randomize();
            finish_item(cmd);
        end
   endtask

endclass
