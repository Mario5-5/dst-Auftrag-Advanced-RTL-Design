-----------------------------------------------------
-- Project : first example
-----------------------------------------------------
-- File    : de10_lite_top.vhd
-- Library : work
-- Author  : michael.pichler@fhnw.ch
-- Company : ISE / FHNW
-- Copyright(C) FHNW
-----------------------------------------------------
-- Description : Toplevel-Wrapper for DE1-SoC Board
-----------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
--use work.first_example_pkg.all;

entity de10_lite_top is
	port(
		clk_50 : in std_ulogic;
		-- Input Peripherals
		sw     : in std_ulogic_vector (1 downto 0);
		-- Output Peripherals
		hex0   : out std_ulogic_vector (6 downto 0)
	);
end entity de10_lite_top;

architecture rtl of de10_lite_top is
begin
	hex0 <= "0010010"; -- zeigt 5 (active low)	
end architecture rtl;
