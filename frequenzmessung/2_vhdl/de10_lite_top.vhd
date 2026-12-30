-----------------------------------------------------
-- Project : frequenzmessung
-----------------------------------------------------
-- File    : de10_lite_top.vhd
-- Library : work
-- Author  : Mario Bärtschi
-- Company : FHNW
-- Copyright(C) FHNW
-----------------------------------------------------
-- Description : Frequenzmessung (dst-Auftrag)
-----------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity de10_lite_top is
  port (
    clk_50 : in  std_logic;
    sw     : in  std_logic_vector(1 downto 0);
    hex0   : out std_logic_vector(6 downto 0)
  );
end entity;

architecture rtl of de10_lite_top is

  -- 50 MHz -> 50 000 000 Takte = 1 s
  constant C_1S : natural := 49_999_999;

  signal tick_cnt : natural range 0 to C_1S := 0;
  signal tick     : std_logic := '0';          -- eine Taktperiode lang '1' pro Sekunde
  signal digit    : natural range 0 to 9 := 0;

  -- 7-Segment-Dekodierung, active low, Bit 6 = g ... Bit 0 = a
  function seg7 (d : natural range 0 to 9) return std_logic_vector is
  begin
    case d is
      when 0 => return "1000000";
      when 1 => return "1111001";
      when 2 => return "0100100";
      when 3 => return "0110000";
      when 4 => return "0011001";
      when 5 => return "0010010";
      when 6 => return "0000010";
      when 7 => return "1111000";
      when 8 => return "0000000";
      when 9 => return "0010000";
    end case;
  end function;

begin

  -- Sekundentakt
  p_tick : process (clk_50)
  begin
    if rising_edge(clk_50) then
      if tick_cnt = C_1S then
        tick_cnt <= 0;
        tick     <= '1';
      else
        tick_cnt <= tick_cnt + 1;
        tick     <= '0';
      end if;
    end if;
  end process;

  -- Zähler, erhöht sich jede Sekunde
  p_count : process (clk_50)
  begin
    if rising_edge(clk_50) then
      if tick = '1' then
        if digit = 9 then
          digit <= 0;
        else
          digit <= digit + 1;
        end if;
      end if;
    end if;
  end process;

  hex0 <= seg7(digit);

end architecture;