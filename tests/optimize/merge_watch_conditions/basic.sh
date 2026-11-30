#!/bin/bash

begin=$(
cat << 'BEGIN'
module proc;
    reg x;
    reg r;
    initial begin
        x = 0;
        r = 0;
    end
    initial begin
        repeat (10000000) begin
            #5 x = ~x;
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

file_before=basic_before.v
echo $begin > $file_before
cat >> $file_before << 'EOF'

    always @(x) begin
        r = x;
    end
    always @(x) begin
        r = x;
    end

EOF
echo $end >> $file_before

file_after=basic_after.v
echo $begin > $file_after
cat >> $file_after << 'EOF'

    always @(x) begin
        r = x;
        r = x;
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

