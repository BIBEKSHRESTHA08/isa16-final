//fpu

module fpu (
    input  logic [15:0] a, b,
    input  logic        FPUOp,   // 0 = FADD, 1 = FMUL
    output logic [15:0] y
);

    // Split the floating-point numbers
    logic sa, sb;
    logic [4:0] ea, eb;
    logic [10:0] ma, mb;

    logic a_zero, b_zero;
    logic a_inf, b_inf;
    logic a_nan, b_nan;

    assign sa = a[15];
    assign sb = b[15];

    assign ea = a[14:10];
    assign eb = b[14:10];

    assign ma = {1'b1, a[9:0]};
    assign mb = {1'b1, b[9:0]};

    // Special values
    assign a_zero = (ea == 0);
    assign b_zero = (eb == 0);

    assign a_inf = (ea == 31) && (a[9:0] == 0);
    assign b_inf = (eb == 31) && (b[9:0] == 0);

    assign a_nan = (ea == 31) && (a[9:0] != 0);
    assign b_nan = (eb == 31) && (b[9:0] != 0);


    // Round a result and convert it back to half precision
    function automatic [15:0] round_pack;
        input logic sign;
        input integer base_exp;
        input logic [63:0] value;
        input integer base_bit;

        integer msb;
        integer shift;
        integer out_exp;
        integer i;

        logic [10:0] sig;
        logic guard_bit;
        logic sticky_bit;
        logic [11:0] rounded;

        begin
            msb = -1;

            // Find the highest set bit
            for (i = 0; i < 64; i = i + 1)
                if (value[i])
                    msb = i;

            if (msb == -1) begin
                round_pack = {sign, 15'd0};
            end
            else begin
                shift = msb - 10;

                // Keep 11 significant bits
                if (shift > 0) begin
                    sig = value >> shift;
                    guard_bit = value[shift - 1];

                    sticky_bit = 0;
                    for (i = 0; i < 64; i = i + 1)
                        if (i < shift - 1)
                            sticky_bit = sticky_bit | value[i];
                end
                else begin
                    sig = value << (-shift);
                    guard_bit = 0;
                    sticky_bit = 0;
                end

                // Round to nearest, ties to even
                rounded = {1'b0, sig} +
                          (guard_bit & (sticky_bit | sig[0]));

                out_exp = base_exp + msb - base_bit;

                // Handle rounding overflow
                if (rounded[11]) begin
                    sig = rounded[11:1];
                    out_exp = out_exp + 1;
                end
                else begin
                    sig = rounded[10:0];
                end

                // Pack the final result
                if (out_exp >= 31)
                    round_pack = {sign, 5'd31, 10'd0};
                else if (out_exp <= 0)
                    round_pack = {sign, 15'd0};
                else
                    round_pack = {sign, out_exp[4:0], sig[9:0]};
            end
        end
    endfunction


    // FADD calculation
    logic add_sign;
    logic [63:0] add_big, add_small, add_value;
    integer add_exp;

    always_comb begin
        add_sign = sa;
        add_exp = ea;
        add_big = 0;
        add_small = 0;
        add_value = 0;

        // Put the larger magnitude first
        if ((ea > eb) || ((ea == eb) && (a[9:0] >= b[9:0]))) begin
            add_sign = sa;
            add_exp = ea;
            add_big = {53'd0, ma} << 40;
            add_small = ({53'd0, mb} << 40) >> (ea - eb);
        end
        else begin
            add_sign = sb;
            add_exp = eb;
            add_big = {53'd0, mb} << 40;
            add_small = ({53'd0, ma} << 40) >> (eb - ea);
        end

        // Add or subtract depending on the signs
        if (sa == sb)
            add_value = add_big + add_small;
        else
            add_value = add_big - add_small;
    end


    // FMUL calculation
    logic [21:0] product;
    logic [63:0] mul_value;
    logic mul_sign;
    integer mul_exp;

    always_comb begin
        mul_sign = sa ^ sb;

        product = ma * mb;
        mul_value = product;

        mul_exp = ea + eb - 15;
    end


    // Select the final operation and handle special values
    always_comb begin
        y = 16'd0;

        if (FPUOp == 0) begin

            // FADD
            if (a_nan || b_nan)
                y = 16'h7E00;

            else if (a_inf && b_inf)
                y = (sa == sb) ? a : 16'h7E00;

            else if (a_inf)
                y = a;

            else if (b_inf)
                y = b;

            else if (a_zero && b_zero)
                y = {sa & sb, 15'd0};

            else if (a_zero)
                y = b;

            else if (b_zero)
                y = a;

            else if (add_value == 0)
                y = 16'h0000;

            else
                y = round_pack(add_sign, add_exp, add_value, 50);

        end
        else begin

            // FMUL
            if (a_nan || b_nan)
                y = 16'h7E00;

            else if ((a_inf && b_zero) || (a_zero && b_inf))
                y = 16'h7E00;

            else if (a_inf || b_inf)
                y = {mul_sign, 5'd31, 10'd0};

            else if (a_zero || b_zero)
                y = {mul_sign, 15'd0};

            else
                y = round_pack(mul_sign, mul_exp, mul_value, 20);

        end
    end

endmodule


