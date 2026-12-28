library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_xorstream_core is
end tb_xorstream_core;

architecture sim of tb_xorstream_core is
    signal clk       : std_logic := '0';
    signal resetn    : std_logic := '0';
    signal load_seed : std_logic := '0';
    signal step_en   : std_logic := '0';
    signal seed_in   : std_logic_vector(31 downto 0) := (others => '0');
    signal data_in   : std_logic_vector(31 downto 0) := (others => '0');
    signal data_out  : std_logic_vector(31 downto 0);
    signal key_out   : std_logic_vector(31 downto 0);

    constant CLK_PERIOD : time := 10 ns;
    signal done         : boolean := false;

    -- Ham tu doi 32-bit sang chuoi HEX (chay duoc tren VHDL-1993 mac dinh)
    function to_hex(val : std_logic_vector(31 downto 0)) return string is
        constant HEX_CHARS : string(1 to 16) := "0123456789ABCDEF";
        variable res       : string(1 to 8);
        variable nibble    : unsigned(3 downto 0);
    begin
        for i in 0 to 7 loop
            nibble := unsigned(val(31 - i*4 downto 28 - i*4));
            res(i + 1) := HEX_CHARS(to_integer(nibble) + 1);
        end loop;
        return res;
    end function;
begin
    DUT: entity work.xorstream_core
        port map (
            clk       => clk,
            resetn    => resetn,
            load_seed => load_seed,
            step_en   => step_en,
            seed_in   => seed_in,
            data_in   => data_in,
            data_out  => data_out,
            key_out   => key_out
        );

    -- Tao xung nhip 100 MHz
    clk <= not clk after CLK_PERIOD / 2 when not done else '0';

    stim_proc: process
        constant TEST_SEED : std_logic_vector(31 downto 0) := x"12345678";
        constant P0        : std_logic_vector(31 downto 0) := x"41424344"; -- "ABCD"
        constant P1        : std_logic_vector(31 downto 0) := x"11223344";
        variable C0, C1    : std_logic_vector(31 downto 0);
        variable D0, D1    : std_logic_vector(31 downto 0);
    begin
        -- 1. Reset he thong (tich cuc muc thap)
        resetn <= '0';
        wait for 30 ns;
        resetn <= '1';
        wait until rising_edge(clk);

        -- 2. Nap SEED lan 1 (de MA HOA)
        seed_in   <= TEST_SEED;
        load_seed <= '1';
        wait until rising_edge(clk);
        load_seed <= '0';
        wait until rising_edge(clk);

        -- 3. Ma hoa P0 -> C0
        data_in <= P0;
        step_en <= '1';
        wait until rising_edge(clk);
        step_en <= '0';
        wait until rising_edge(clk);
        C0 := data_out;
        report "MA HOA P0 = 0x" & to_hex(P0) & " -> C0 = 0x" & to_hex(C0);

        -- 4. Ma hoa P1 -> C1
        data_in <= P1;
        step_en <= '1';
        wait until rising_edge(clk);
        step_en <= '0';
        wait until rising_edge(clk);
        C1 := data_out;
        report "MA HOA P1 = 0x" & to_hex(P1) & " -> C1 = 0x" & to_hex(C1);

        -- 5. Nap lai dung SEED ban dau (de GIAI MA)
        wait for 20 ns;
        seed_in   <= TEST_SEED;
        load_seed <= '1';
        wait until rising_edge(clk);
        load_seed <= '0';
        wait until rising_edge(clk);

        -- 6. Giai ma C0 -> D0
        data_in <= C0;
        step_en <= '1';
        wait until rising_edge(clk);
        step_en <= '0';
        wait until rising_edge(clk);
        D0 := data_out;
        report "GIAI MA C0 = 0x" & to_hex(C0) & " -> D0 = 0x" & to_hex(D0);

        -- 7. Giai ma C1 -> D1
        data_in <= C1;
        step_en <= '1';
        wait until rising_edge(clk);
        step_en <= '0';
        wait until rising_edge(clk);
        D1 := data_out;
        report "GIAI MA C1 = 0x" & to_hex(C1) & " -> D1 = 0x" & to_hex(D1);

        -- 8. Kiem chung ket qua
        if (D0 = P0) and (D1 = P1) then
            report "KET QUA: TAT CA DUNG! (Giai ma khop 100% ban ro)";
        else
            report "KET QUA: CO LOI! (Giai ma KHONG khop ban ro)" severity error;
        end if;

        wait for 30 ns;
        done <= true;
        wait;
    end process;
end sim;