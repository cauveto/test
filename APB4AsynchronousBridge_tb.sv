`timescale 1ns/1ps

module APB4AsynchronousBridge_tb;
    
    // Parameters
    parameter ADDR_WIDTH = 32;
    parameter DATA_WIDTH = 32;
    parameter CLK_PERIOD_SLAVE = 10;    // 10ns -> 100MHz
    parameter CLK_PERIOD_MASTER = 8;    // 8ns -> 125MHz
    
    // Signals
    logic clk_apb, clk_slave;
    logic rst_n, presetn;
    
    // APB Slave Interface
    logic [ADDR_WIDTH-1:0] paddr;
    logic pwrite;
    logic psel;
    logic penable;
    logic [DATA_WIDTH-1:0] pwdata;
    logic [DATA_WIDTH-1:0] prdata;
    logic pready;
    logic pslverr;
    
    // APB Master Interface
    logic [ADDR_WIDTH-1:0] paddr_m;
    logic pwrite_m;
    logic psel_m;
    logic penable_m;
    logic [DATA_WIDTH-1:0] pwdata_m;
    logic [DATA_WIDTH-1:0] prdata_m;
    logic pready_m;
    logic pslverr_m;
    
    // DUT instantiation
    APB4AsynchronousBridge #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk_apb(clk_apb),
        .rst_n(rst_n),
        .pclk(clk_slave),
        .presetn(presetn),
        .paddr(paddr),
        .pwrite(pwrite),
        .psel(psel),
        .penable(penable),
        .pwdata(pwdata),
        .prdata(prdata),
        .pready(pready),
        .pslverr(pslverr),
        .paddr_m(paddr_m),
        .pwrite_m(pwrite_m),
        .psel_m(psel_m),
        .penable_m(penable_m),
        .pwdata_m(pwdata_m),
        .prdata_m(prdata_m),
        .pready_m(pready_m),
        .pslverr_m(pslverr_m)
    );
    
    // Master side response simulator (APB slave on master side)
    always @(posedge clk_apb) begin
        if (psel_m && penable_m) begin
            prdata_m <= 32'hDEADBEEF;  // Return dummy read data
            pready_m <= 1'b1;
            pslverr_m <= 1'b0;
        end else begin
            pready_m <= 1'b0;
            pslverr_m <= 1'b0;
        end
    end
    
    // Clock generation for slave
    always begin
        clk_slave = 1'b0;
        #(CLK_PERIOD_SLAVE/2);
        clk_slave = 1'b1;
        #(CLK_PERIOD_SLAVE/2);
    end
    
    // Clock generation for master
    always begin
        clk_apb = 1'b0;
        #(CLK_PERIOD_MASTER/2);
        clk_apb = 1'b1;
        #(CLK_PERIOD_MASTER/2);
    end
    
    // Test sequence
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, APB4AsynchronousBridge_tb);
        
        // Initialize
        rst_n = 1'b0;
        presetn = 1'b0;
        psel = 1'b0;
        penable = 1'b0;
        paddr = 32'h0;
        pwrite = 1'b0;
        pwdata = 32'h0;
        
        // Wait for reset
        #50;
        rst_n = 1'b1;
        presetn = 1'b1;
        
        // Wait for synchronization
        #100;
        
        // ========== WRITE TRANSACTION ==========
        $display("\n========== WRITE TRANSACTION ==========");
        $display("@ %0t: Starting APB write transaction", $time);
        
        // Setup phase (psel asserted, penable deasserted)
        psel = 1'b1;
        penable = 1'b0;
        paddr = 32'h1000;      // Address
        pwrite = 1'b1;         // Write
        pwdata = 32'hCAFEBABE; // Data to write
        
        $display("@ %0t: APB Setup: addr=0x%h, data=0x%h, write=%b", 
                 $time, paddr, pwdata, pwrite);
        
        // Wait one slave clock
        @(posedge clk_slave);
        
        // Access phase (psel and penable asserted)
        penable = 1'b1;
        $display("@ %0t: APB Access phase started", $time);
        
        // Wait for pready
        wait(pready == 1'b1);
        $display("@ %0t: APB pready asserted, data valid", $time);
        
        // Deassert signals
        psel = 1'b0;
        penable = 1'b0;
        
        $display("@ %0t: APB transaction completed", $time);
        
        // Wait for master side to complete
        #500;
        
        // Verify master side received correct data
        $display("\n========== MASTER SIDE VERIFICATION ==========");
        $display("Master Address: 0x%h (expected: 0x1000)", paddr_m);
        $display("Master Write:   %b (expected: 1)", pwrite_m);
        $display("Master Data:    0x%h (expected: 0xCAFEBABE)", pwdata_m);
        
        // End simulation
        #100;
        $display("\n========== SIMULATION COMPLETE ==========");
        $finish;
    end
    
    // Monitor
    initial begin
        $monitor("@ %0t: slave_toggle=%b, master_toggle=%b, pready=%b, psel_m=%b, penable_m=%b, pready_m=%b",
                 $time, dut.slave_toggle, dut.master_toggle, pready, psel_m, penable_m, pready_m);
    end

endmodule
