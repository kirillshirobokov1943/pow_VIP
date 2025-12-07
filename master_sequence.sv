class master_sequence_simple extends uvm_sequence #(master_sequence_item);
    `uvm_object_utils(master_sequence_simple);

    function new(string name = "master");
      super.new(name);
   endfunction

   task body ();  //т.к. есть ожидание - динамический процесс => task
        master_sequence_item cmd;
        cmd = master_sequence_item::type_id::create ("cmd");
        //цикл 100 пакетов
        for (int i = 0; i <150; i++) begin
            //цикл одного пакета из 5 транзакций: 4 c tlast = 0;  1 с tlast = 1;
            repeat (4) begin
                start_item (cmd);
                cmd.randomize () with {tlast == 0;};  //!!!cmd.tlast
                finish_item (cmd);
            end
            start_item (cmd);
            cmd.randomize () with {tlast == 1;};   //!!!
            finish_item (cmd);
        end
   endtask

endclass