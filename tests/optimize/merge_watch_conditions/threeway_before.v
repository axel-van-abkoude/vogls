module proc; reg x; reg y; reg r; initial begin x = 0; y = 0; r = 0; end initial begin repeat (10000000) begin #5 x = ~x; #5 y = ~y; end $finish; end

    always @(x) begin
        r = x && y;
    end
    always @(y) begin
        r = x && y;
    end
    always @(x or y) begin
        r = y && x;
    end

endmodule
