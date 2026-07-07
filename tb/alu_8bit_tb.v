`timescale 1ns/1ps

module alu_8bit_tb;

    reg  [7:0] A;
    reg  [7:0] B;
    reg  [3:0] opcode;

    wire [7:0] result;
    wire zero;
    wire negative;
    wire carry;
    wire overflow;

    integer passed;
    integer failed;

    alu_8bit dut (
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .negative(negative),
        .carry(carry),
        .overflow(overflow)
    );

    task check;
        input [255:0] test_name;
        input [7:0] expected_result;
        input expected_zero;
        input expected_negative;
        input expected_carry;
        input expected_overflow;

        begin
            if (
                (result === expected_result) &&
                (zero === expected_zero) &&
                (negative === expected_negative) &&
                (carry === expected_carry) &&
                (overflow === expected_overflow)
            ) begin
                $display(
                    "[PASS] %0s | result=%b zero=%b negative=%b carry=%b overflow=%b",
                    test_name,
                    result,
                    zero,
                    negative,
                    carry,
                    overflow
                );
                passed = passed + 1;
            end
            else begin
                $display("[FAIL] %0s", test_name);
                $display(
                    "       Got      result=%b zero=%b negative=%b carry=%b overflow=%b",
                    result,
                    zero,
                    negative,
                    carry,
                    overflow
                );
                $display(
                    "       Expected result=%b zero=%b negative=%b carry=%b overflow=%b",
                    expected_result,
                    expected_zero,
                    expected_negative,
                    expected_carry,
                    expected_overflow
                );
                failed = failed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("waves/alu_8bit.vcd");
        $dumpvars(0, alu_8bit_tb);

        passed = 0;
        failed = 0;

        A = 8'd10;
        B = 8'd5;
        opcode = 4'b0000;
        #10;
        check("ADD 10 + 5", 8'd15, 1'b0, 1'b0, 1'b0, 1'b0);

        A = 8'd255;
        B = 8'd1;
        opcode = 4'b0000;
        #10;
        check("ADD carry 255 + 1", 8'd0, 1'b1, 1'b0, 1'b1, 1'b0);

        A = 8'd127;
        B = 8'd1;
        opcode = 4'b0000;
        #10;
        check("ADD overflow 127 + 1", 8'b10000000, 1'b0, 1'b1, 1'b0, 1'b1);

        A = 8'b10000000;
        B = 8'b10000000;
        opcode = 4'b0000;
        #10;
        check("ADD overflow -128 + -128", 8'b00000000, 1'b1, 1'b0, 1'b1, 1'b1);

        A = 8'd10;
        B = 8'd5;
        opcode = 4'b0001;
        #10;
        check("SUB 10 - 5", 8'd5, 1'b0, 1'b0, 1'b1, 1'b0);

        A = 8'd5;
        B = 8'd10;
        opcode = 4'b0001;
        #10;
        check("SUB borrow 5 - 10", 8'b11111011, 1'b0, 1'b1, 1'b0, 1'b0);

        A = 8'd5;
        B = 8'd5;
        opcode = 4'b0001;
        #10;
        check("SUB zero 5 - 5", 8'd0, 1'b1, 1'b0, 1'b1, 1'b0);

        A = 8'b10000000;
        B = 8'd1;
        opcode = 4'b0001;
        #10;
        check("SUB overflow -128 - 1", 8'b01111111, 1'b0, 1'b0, 1'b1, 1'b1);

        A = 8'd127;
        B = 8'b11111111;
        opcode = 4'b0001;
        #10;
        check("SUB overflow 127 - -1", 8'b10000000, 1'b0, 1'b1, 1'b0, 1'b1);

        A = 8'b11001100;
        B = 8'b10101010;
        opcode = 4'b0010;
        #10;
        check("AND", 8'b10001000, 1'b0, 1'b1, 1'b0, 1'b0);

        A = 8'b00000000;
        B = 8'b11111111;
        opcode = 4'b0010;
        #10;
        check("AND zero", 8'b00000000, 1'b1, 1'b0, 1'b0, 1'b0);

        A = 8'b11001100;
        B = 8'b10101010;
        opcode = 4'b0011;
        #10;
        check("OR", 8'b11101110, 1'b0, 1'b1, 1'b0, 1'b0);

        A = 8'b11001100;
        B = 8'b10101010;
        opcode = 4'b0100;
        #10;
        check("XOR", 8'b01100110, 1'b0, 1'b0, 1'b0, 1'b0);

        A = 8'b10101010;
        B = 8'b10101010;
        opcode = 4'b0100;
        #10;
        check("XOR zero", 8'b00000000, 1'b1, 1'b0, 1'b0, 1'b0);

        A = 8'b11001100;
        B = 8'b00000000;
        opcode = 4'b0101;
        #10;
        check("NOT", 8'b00110011, 1'b0, 1'b0, 1'b0, 1'b0);

        A = 8'b01111111;
        B = 8'b00000000;
        opcode = 4'b0101;
        #10;
        check("NOT negative result", 8'b10000000, 1'b0, 1'b1, 1'b0, 1'b0);

        A = 8'b00001111;
        B = 8'b00000000;
        opcode = 4'b0110;
        #10;
        check("SHL normal", 8'b00011110, 1'b0, 1'b0, 1'b0, 1'b0);

        A = 8'b10000001;
        B = 8'b00000000;
        opcode = 4'b0110;
        #10;
        check("SHL carry out", 8'b00000010, 1'b0, 1'b0, 1'b1, 1'b0);

        A = 8'b11110000;
        B = 8'b00000000;
        opcode = 4'b0111;
        #10;
        check("SHR normal", 8'b01111000, 1'b0, 1'b0, 1'b0, 1'b0);

        A = 8'b00000001;
        B = 8'b00000000;
        opcode = 4'b0111;
        #10;
        check("SHR carry out", 8'b00000000, 1'b1, 1'b0, 1'b1, 1'b0);

        A = 8'd20;
        B = 8'd0;
        opcode = 4'b1000;
        #10;
        check("INC 20", 8'd21, 1'b0, 1'b0, 1'b0, 1'b0);

        A = 8'd255;
        B = 8'd0;
        opcode = 4'b1000;
        #10;
        check("INC carry 255", 8'd0, 1'b1, 1'b0, 1'b1, 1'b0);

        A = 8'd127;
        B = 8'd0;
        opcode = 4'b1000;
        #10;
        check("INC overflow 127", 8'b10000000, 1'b0, 1'b1, 1'b0, 1'b1);

        A = 8'd20;
        B = 8'd0;
        opcode = 4'b1001;
        #10;
        check("DEC 20", 8'd19, 1'b0, 1'b0, 1'b1, 1'b0);

        A = 8'd0;
        B = 8'd0;
        opcode = 4'b1001;
        #10;
        check("DEC borrow 0", 8'b11111111, 1'b0, 1'b1, 1'b0, 1'b0);

        A = 8'b10000000;
        B = 8'd0;
        opcode = 4'b1001;
        #10;
        check("DEC overflow -128", 8'b01111111, 1'b0, 1'b0, 1'b1, 1'b1);

        A = 8'b10101010;
        B = 8'b01010101;
        opcode = 4'b1111;
        #10;
        check("DEFAULT invalid opcode", 8'b00000000, 1'b1, 1'b0, 1'b0, 1'b0);

        $display("");
        $display("========================================");
        $display("FINAL ALU VERIFICATION SUMMARY");
        $display("========================================");
        $display("PASSED: %0d", passed);
        $display("FAILED: %0d", failed);
        $display("TOTAL : %0d", passed + failed);
        $display("========================================");

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");

        $display("========================================");

        $finish;

    end

endmodule