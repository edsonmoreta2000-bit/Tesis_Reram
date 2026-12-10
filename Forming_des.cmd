File {
  Grid       = "@tdr@"
  Plot       = "@tdrdat@"
  Current    = "@plot@"
  Output     = "@log@"
  Param      = "@parameter@"
  MIMBand    = "n@node@"
  MIMCurrent = "n@node@"
}

Electrode {
  { name="top"    voltage=0.0 Material="TiN" }
  { name="bottom" voltage=0.0 Material="TiN" }
}

Thermode {
  { name="top"    temperature=300 }
  { name="bottom" temperature=300 }
}

Plot {
  VertexIndex Potential ElectricField InsulatorElectricField
  ConductionBandEnergy ValenceBandEnergy
  eDensity hDensity TotalCurrent
  ReRAMParticle ReRAMPotential ReRAMTemperature ReRAMField ReRAMCurrent
  MIMParticle MIMDefect1Conc MIMDefect2Conc MIMDefectConc MIMElectronConc MIMChargeConc
}

Physics {
  Temperature = 300
  AreaFactor  = 0.085
  Traps(( KmcReram ))

  KMCDefects(
    ConductanceEquation
    TrapAssistedTunneling
    HeatEquation
    UpdateKMCTemperature
    Particle1(Name="Oxygen")
    Particle2(Name="Vacancy" kmcmim1 EtEmpty=3.0 EtFill=3.2 Xsection=1e-14 XsectionT2T=1e-14)
    Filament1(Name="ImmobileVacancy" kmcmim2 EtEmpty=3.0 EtFill=3.2 Xsection=1e-14 XsectionT2T=1e-14)
  )

  KMC_MIM_Transport(
    #IncludeMIMChargeInPoisson
    PrintBandDiagram
    #PrintDefectOccupancy
    #PrintMIMEventStatistics
    #PrintMIMRates
    RateEquationCurrent
    DeltaTrapPotential
    DirectTunneling
    PooleFrenkelEmission
    TrapToTrapTunneling(MultiPhonon)
    InelasticElectrodeToTrapTunneling
    InelasticTrapToElectrodeTunneling
    InelasticIncludePZero
    InelasticIgnorePMinus
    ImageChargeBarrierLowering
  )
}

Physics (Material = "TiN") {
  KMCDefects(
    Diffusion(Particle1(Frequency=1e10 Ea=0.4 Dipole=-2e-7))
  )
}

# Defectos iniciales solo en Forming (nunca en Filament1, nunca en Reset/Set)
Physics (Material = "HfO2") {
  KMCDefects(
    Particle1(Conc=1e18)
    Particle2(Conc=1e18)
  )
}

Physics (Region = "Weak.HfO2") {
  KMCDefects(
    FrenkelPair1(
      Particle1(Region="Weak.HfO2")
      Particle2(Region="Weak.HfO2")
      SameSite
    )
    Generation(FrenkelPair1(Frequency=1e8 Ea=@Ea_gen@ Dipole=2e-7))
    Recombination(FrenkelPair1(Frequency=1e9 Ea=0.6 Dipole=0))
    Diffusion(Particle1(Frequency=1e10 Ea=0.4 Dipole=-2e-7))
    Diffusion(Particle2(Frequency=1e10 Ea=0.4 Dipole=2e-7))
    FilamentGrowth(Filament1(Frequency=5e10 Ea=@Ea_grow@ Dipole=4e-6 Particle2))
    FilamentRecession(Filament1(Frequency=1e9 Ea=1.30 Dipole=0 Particle2))
  )
}

Physics (Region = "SwitchGap.HfO2") {
  KMCDefects(
    FrenkelPair1(
      Particle1(Region="SwitchGap.HfO2")
      Particle2(Region="SwitchGap.HfO2")
      SameSite
    )
    Generation(FrenkelPair1(Frequency=1e8 Ea=@Ea_gen@ Dipole=2e-7))
    Recombination(FrenkelPair1(Frequency=1e9 Ea=0.6 Dipole=0))
    Diffusion(Particle1(Frequency=1e10 Ea=0.4 Dipole=-2e-7))
    Diffusion(Particle2(Frequency=1e10 Ea=0.4 Dipole=2e-7))
    FilamentGrowth(Filament1(Frequency=5e10 Ea=@Ea_grow@ Dipole=4e-6 Particle2))
    FilamentRecession(Filament1(Frequency=1e9 Ea=1.30 Dipole=0 Particle2))
  )
}

Physics (Region = "Hf.reservoir") {
  KMCDefects(
    Diffusion(Particle1(Frequency=8e9 Ea=0.65 Dipole=-1e-6))
  )
}

# Semillas del filamento únicamente en las interfaces reales del óxido
Physics (MaterialInterface = "TiN/HfO2")     { KMCDefects(FilamentSeeds(Filament1)) }
Physics (MaterialInterface = "Hafnium/HfO2") { KMCDefects(FilamentSeeds(Filament1)) }

Math {
  Extrapolate
  NumberOfThreads = 4
  Iterations = 120
  transient = BE
  KMC(
    RandomSeed = 1
    CurrentCompliance(Contact="top" MinVal=-70e-6 MaxVal=70e-6 MaxTATTrapNumber=200 MaxConductance=1e-8)
    MinLocation = (0.000, -0.020, 0.000)
    MaxLocation = (0.075,  0.020, 0.000)
    CellLength = 0.0005
    AlignCellsToRefLocation
    RefLocation = (0.03025, 0.00025, 0.000)
    ReferenceElectrode = "bottom"
    UseKMCTimeStep
    # MoreFrequentRateResets
    ApproximateBessel
    IntegrationPoints = 64
    Trap2ElecMinDist = 0.0005
    Trap2TrapMinDist = 0.0005
    MaxTrapNumberChange = 10
    MaxTrapNumber = 1500 #Con eset valor pongo cuanyas particulas formaran el filamento
    TargetParticle(Filament1)
    PlotKMCStatistics
  )
}

Solve {
  Coupled(Iterations=80) { Poisson Contact }
  Transient(
    InitialTime=0.0 FinalTime=0.20 InitialStep=0.001
    Increment=1.2 MaxStep=1e30
    Goal { Name="top" Voltage=3.0 }
  ) {
    Coupled(Iterations=80) { Poisson Contact }
    Plot(FilePrefix="snap_forming" Time=(0.1613; 0.1633; 0.1653; 0.1673; 0.1693) NoOverwrite)
  }
}
