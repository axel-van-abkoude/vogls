module proc; reg x; reg r; initial begin x = 0; r = 0; end initial begin repeat (10000000) begin #5 x = ~x; end $finish; end

    always @(x) begin
        r = x;
    end
    always @(x) begin
        r = x;
    end

endmodule
