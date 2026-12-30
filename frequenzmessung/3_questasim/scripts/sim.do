#---------------------------------------------------
# Project : first_example
#---------------------------------------------------
# File    : sim.do
# Author  : michael.pichler@fhnw.ch
# Company : ISE / FHNW
# Copyright(C) FHNW
#---------------------------------------------------
# Description : Stimulis
#---------------------------------------------------

# restart the simulation
restart -f -nowave

# Add signals & variables to the wave window
#-----------------------------------------------------
do scripts/wave.do

# Run
#-----------------------------------------------------
run -all
