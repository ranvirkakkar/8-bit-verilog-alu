module alu_8bit (
    input  wire [7:0] A,
    input  wire [7:0] B,
    input  wire [3:0] opcode,
    output reg  [7:0] result,
    output wire zero,
    output wire negative,
    output reg  carry,
    output reg  overflow
);

    reg [8:0] temp;

    always @(*) begin
        result = 8'b00000000;
        carry = 1'b0;
        overflow = 1'b0;
        temp = 9'b000000000;

        case (opcode)

            4'b0000: begin
                temp = {1'b0, A} + {1'b0, B};
                result = temp[7:0];
                carry = temp[8];
                overflow = (~(A[7] ^ B[7])) & (result[7] ^ A[7]);
            end

            4'b0001: begin
                result = A - B;
                carry = (A >= B);
                overflow = (A[7] ^ B[7]) & (result[7] ^ A[7]);
            end

            4'b0010: begin
                result = A & B;
            end

            4'b0011: begin
                result = A | B;
            end

            4'b0100: begin
                result = A ^ B;
            end

            4'b0101: begin
                result = ~A;
            end

            4'b0110: begin
                result = A << 1;
                carry = A[7];
            end

            4'b0111: begin
                result = A >> 1;
                carry = A[0];
            end

            4'b1000: begin
                temp = {1'b0, A} + 9'b000000001;
                result = temp[7:0];
                carry = temp[8];
                overflow = (~A[7]) & result[7];
            end

            4'b1001: begin
                result = A - 1'b1;
                carry = (A != 8'b00000000);
                overflow = A[7] & (~result[7]);
            end

            default: begin
                result = 8'b00000000;
                carry = 1'b0;
                overflow = 1'b0;
            end

        endcase
    end

    assign zero = (result == 8'b00000000);
    assign negative = result[7];

endmodule