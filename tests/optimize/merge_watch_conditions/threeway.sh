#!/bin/bash

file_before=threeway_before.v
file_after=threeway_after.v

begin=$(
cat << 'BEGIN'
module proc;
    reg x; reg y; reg r;
    initial begin
        x = 0; y = 0; r = 0;
    end
    initial begin
        repeat (10000000) begin
            #5 x = ~x;
            #5 y = ~y;
        end
        $finish;
    end
BEGIN
)

end=$(
cat << 'END'
endmodule
END
)

echo $begin > $file_before
cat >> $file_before << 'EOF'

    always @(x) begin
        r = x && y;
    end
    always @(y) begin
        r = x && y;
    end
    always @(x or y) begin
        r = y && x;
    end

EOF
echo $end >> $file_before

echo $begin > $file_after
cat >> $file_after << 'EOF'

    always @(x) begin
        r = y && x;
        r = x && y;
    end

    always @(y) begin
        r = y && x;
        r = x && y;
    end

EOF
echo $end >> $file_after

for opt in 0 1
do
  echo "=== $file_before === opt: $opt"
  vogls --opt-rounds=$opt --emit-ir --no-run $file_before \
  | sed -n "/proc always/,$$p"
  echo "=== $file_after === opt: $opt"
  vogls --opt-rounds=$opt --emit-ir --no-run $file_after \
  | sed -n "/proc always/,$$p"
done

for opt in 0 1
do
  echo -n "--- $file_before --- opt: $opt"
  time vogls --opt-rounds=$opt $file_before > /dev/null
  echo -n "--- $file_after --- opt: $opt"
  time vogls --opt-rounds=$opt $file_after > /dev/null
done

