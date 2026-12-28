----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/25/2026 12:47:36 PM
-- Design Name: 
-- Module Name: xorstream_core - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity xorstream_core is
    Port (
        clk       : in  std_logic;
        resetn    : in  std_logic;
        load_seed : in  std_logic;
        step_en   : in  std_logic;
        seed_in   : in  std_logic_vector(31 downto 0);
        data_in   : in  std_logic_vector(31 downto 0);
        data_out  : out std_logic_vector(31 downto 0);
        key_out   : out std_logic_vector(31 downto 0)
    );
end xorstream_core;

architecture Behavioral of xorstream_core is
    signal lfsr_reg : std_logic_vector(31 downto 0) := x"ACE12345";
    signal feedback : std_logic;
    signal data_reg : std_logic_vector(31 downto 0) := (others => '0');
    signal load_d   : std_logic := '0';
    signal step_d   : std_logic := '0';
begin
    -- Da thuc nguyen thuy bac 32: x^32 + x^22 + x^2 + x + 1
    feedback <= lfsr_reg(31) xor lfsr_reg(21) xor lfsr_reg(1) xor lfsr_reg(0);

    process(clk)
    begin
        if rising_edge(clk) then
            if resetn = '0' then
                lfsr_reg <= x"ACE12345";
                data_reg <= (others => '0');
                load_d   <= '0';
                step_d   <= '0';
            else
                -- Bat suon len cua tin hieu dieu khien tu thanh ghi AXI
                load_d <= load_seed;
                step_d <= step_en;

                if (load_seed = '1' and load_d = '0') then
                    if seed_in = x"00000000" then
                        lfsr_reg <= x"ACE12345"; -- Tranh seed 0 lam ket LFSR
                    else
                        lfsr_reg <= seed_in;
                    end if;
                elsif (step_en = '1' and step_d = '0') then
                    data_reg <= data_in xor lfsr_reg;
                    lfsr_reg <= lfsr_reg(30 downto 0) & feedback;
                end if;
            end if;
        end if;
    end process;

    data_out <= data_reg;
    key_out  <= lfsr_reg;
end Behavioral;
