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
    clk_50   : in  std_logic;
    sw       : in  std_logic_vector(1 downto 0);
    gpio_in  : in  std_logic;                    -- GPIO_0(1): zu messendes Signal
    gpio_out : out std_logic;                    -- GPIO_0(0): 1-kHz-Testsignal
    hex0     : out std_logic_vector(6 downto 0);
    hex1     : out std_logic_vector(6 downto 0);
    hex2     : out std_logic_vector(6 downto 0);
    hex3     : out std_logic_vector(6 downto 0);
    hex4     : out std_logic_vector(6 downto 0);
    hex5     : out std_logic_vector(6 downto 0)
  );
end entity;

architecture rtl of de10_lite_top is

  constant C_1S        : natural := 49_999_999;  -- 50 MHz -> 1 s
  constant C_HALF_SIGNAL : natural := 24_999;      -- 25 000 Takte = halbe Periode bei 1 kHz

  signal tick_cnt : natural range 0 to C_1S := 0;
  signal tick     : std_logic := '0';

  -- Testgenerator
  signal gen_cnt : natural range 0 to C_HALF_SIGNAL := 0;
  signal gen_out : std_logic := '0';

  -- Synchronisierer und Flankenerkennung
  signal sync_ff1  : std_logic := '0';
  signal sync_ff2  : std_logic := '0';
  signal sync_prev : std_logic := '0';
  signal rise      : std_logic;

  -- Signalzähler und Messwert
  signal sig_cnt : unsigned(19 downto 0) := (others => '0');
  signal meas    : unsigned(19 downto 0) := (others => '0');

  -- Double Dabble
  signal conv_s : unsigned(43 downto 0) := (others => '0');
  signal conv_i : natural range 0 to 21 := 21;
  signal bcd    : unsigned(23 downto 0) := (others => '0');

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
      when others => return "1111111";
    end case;
  end function;

begin

  gpio_out <= gen_out;
  rise     <= sync_ff2 and not sync_prev;   -- '1' bei steigender Flanke

  -- Testgenerator: 1 kHz Rechtecksignal
  p_gen : process (clk_50)
  begin
    if rising_edge(clk_50) then
      if gen_cnt = C_HALF_SIGNAL then
        gen_cnt <= 0;
        gen_out <= not gen_out;
      else
        gen_cnt <= gen_cnt + 1;
      end if;
    end if;
  end process;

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

  -- Synchronisierer: zwei Flip-Flops, dann der vorherige Wert für die Flankenerkennung
  p_sync : process (clk_50)
  begin
    if rising_edge(clk_50) then
      sync_ff1  <= gpio_in;
      sync_ff2  <= sync_ff1;
      sync_prev <= sync_ff2;
    end if;
  end process;

  -- Signalzähler: zählt Flanken während einer Sekunde
  p_sigcnt : process (clk_50)
  begin
    if rising_edge(clk_50) then
      if tick = '1' then
        meas    <= sig_cnt;                -- Messwert der letzten Sekunde
        sig_cnt <= (others => '0');
      elsif rise = '1' then
        sig_cnt <= sig_cnt + 1;
      end if;
    end if;
  end process;

  -- Binär nach BCD (wie Stufe 2), wandelt den Messwert um
  p_bcd : process (clk_50)
  begin
    if rising_edge(clk_50) then
      if tick = '1' then
        conv_i <= 0;
      elsif conv_i = 0 then
        conv_s <= resize(meas, 44);
        conv_i <= 1;
      elsif conv_i <= 20 then
        conv_s <= dd_step(conv_s);
        conv_i <= conv_i + 1;
      else
        bcd <= conv_s(43 downto 20);
      end if;
    end if;
  end process;

  hex0 <= seg7(std_logic_vector(bcd(3 downto 0)));
  hex1 <= seg7(std_logic_vector(bcd(7 downto 4)));
  hex2 <= seg7(std_logic_vector(bcd(11 downto 8)));
  hex3 <= seg7(std_logic_vector(bcd(15 downto 12)));
  hex4 <= seg7(std_logic_vector(bcd(19 downto 16)));
  hex5 <= seg7(std_logic_vector(bcd(23 downto 20)));

end architecture;