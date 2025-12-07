interface AXI_inf (input logic clk, input logic aresetn);
    logic tvalid;
    logic tready;
    logic [31:0] tdata;
    logic tid;
    logic tlast;

    /*
Описание свойств протокола AXI:
    1)если передатчик выставил valid, то он остается до тех пор, пока не юудет подтверждена переача с помощью ready (за искл aresetn)
    2)если выстален вигнал valid, то на эdata не должно быть x
    3)если s_tdata = 0, то s_tid =0
*/
    property p1;
        @(posedge clk) disable iff (!aresetn)
        (tvalid && !tready)|-> tvalid until (tvalid && tready);
    endproperty

    property p2;
        @(posedge clk) (tvalid) |-> !$isunknown(tdata);
    endproperty

    property p3;
        @(posedge clk) (tdata == '0) |-> (~tid);
    endproperty

    assert property (p1);
    assert property (p2);
    assert property (p3);

endinterface