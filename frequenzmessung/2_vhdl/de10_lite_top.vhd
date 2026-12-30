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
    hex0   : out std_logic_vector(6 downto 0);
    hex1   : out std_logic_vector(6 downto 0);
    hex2   : out std_logic_vector(6 downto 0);
    hex3   : out std_logic_vector(6 downto 0);
    hex4   : out std_logic_vector(6 downto 0);
    hex5   : out std_logic_vector(6 downto 0)
  );
end entity;

architecture rtl of de10_lite_top is

  constant C_1S  : natural := 49_999_999;   -- 50 MHz -> 1 s
  constant C_MAX : natural := 999_999;      -- höchster Dezimalwert der Anzeige

  signal tick_cnt : natural range 0 to C_1S := 0;
  signal tick     : std_logic := '0';
  signal value    : unsigned(19 downto 0) := (others => '0');

  -- Double Dabble
  signal conv_s : unsigned(43 downto 0) := (others => '0');  -- 24 Bit BCD + 20 Bit binär
  signal conv_i : natural range 0 to 21 := 21;               -- 21 = fertig/idle
  signal bcd    : unsigned(23 downto 0) := (others => '0');

  -- Ein Schritt des Double Dabble: Ziffern >= 5 um 3 erhöhen, dann um 1 Bit schieben
  function dd_step (s : unsigned(43 downto 0)) return unsigned is
    variable t : unsigned(43 downto 0);
  begin
    t := s;
    for j in 0 to 5 loop
      if t(23 + 4*j downto 20 + 4*j) >= 5 then
        t(23 + 4*j downto 20 + 4*j) := t(23 + 4*j downto 20 + 4*j) + 3;
      end if;
    end loop;
    return shift_left(t, 1);
  end function;

  -- 7-Segment-Dekodierung, active low, Bit 6 = g ... Bit 0 = a
  function seg7 (d : std_logic_vector(3 downto 0)) return std_logic_vector is
  begin
    case d is
      when "0000" => return "1000000";
      when "0001" => return "1111001";
      when "0010" => return "0100100";
      when "0011" => return "0110000";
      when "0100" => return "0011001";
      when "0101" => return "0010010";
      when "0110" => return "0000010";
      when "0111" => return "1111000";
      when "1000" => return "0000000";
      when "1001" => return "0010000";
      when others => return "1111111";   -- aus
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

  -- Zähler, erhöht sich jede Sekunde und springt bei C_MAX auf 0
  p_count : process (clk_50)
  begin
    if rising_edge(clk_50) then
      if tick = '1' then
        if value = C_MAX then
          value <= (others => '0');
        else
          value <= value + 1;
        end if;
      end if;
    end if;
  end process;

  -- Binär nach BCD, sequenziell über 20 Takte
  p_bcd : process (clk_50)
  begin
    if rising_edge(clk_50) then
      if tick = '1' then
        conv_i <= 0;                            -- Umwandlung anstossen
      elsif conv_i = 0 then
        conv_s <= resize(value, 44);            -- Binärwert laden
        conv_i <= 1;
      elsif conv_i <= 20 then
        conv_s <= dd_step(conv_s);              -- 20 Schritte für 20 Bit
        conv_i <= conv_i + 1;
      else
        bcd <= conv_s(43 downto 20);            -- Ergebnis übernehmen
      end if;
    end if;
  end process;

  -- Ausgabe: jede BCD-Ziffer auf eine Anzeige
  hex0 <= seg7(std_logic_vector(bcd(3 downto 0)));
  hex1 <= seg7(std_logic_vector(bcd(7 downto 4)));
  hex2 <= seg7(std_logic_vector(bcd(11 downto 8)));
  hex3 <= seg7(std_logic_vector(bcd(15 downto 12)));
  hex4 <= seg7(std_logic_vector(bcd(19 downto 16)));
  hex5 <= seg7(std_logic_vector(bcd(23 downto 20)));

end architecture;