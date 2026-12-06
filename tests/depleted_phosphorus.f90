program depleted_phosphorus
    use parm
    implicit none
    verbose = .false.
    numsl = 2
    numOFE = 1
    numYears = 1
    mxnp = 1
    nfdb = 1
    mno = 1
    mapest = 1
    mafert = 1
    mautof = 1
    numCrop = 1
    call allocateParameters
    call initializeObjects
    iofe = 1
    icrop = 1
    rsdco_pl = 0.1
    cmn = 0.
    rtn = 0.1
    soilTemperature = 15.
    soilWaterFC = 0.3
    soilWater = 0.2
    sol_no3 = 1.
    sol_orgn = 1.
    sol_fon = 1.
    soilResidue(:,1) = [100., 0.]
    call computeNutrientMineralization
    if (any(sol_fop /= 0.) .or. any(sol_labp /= 0.) .or. any(soilActOrgP /= 0.)) error stop 'created P'
    if (abs(soilResidue(1,1) - 99.99) > 1.e-5) error stop 'missing P must limit carbon-bearing residue'
    if (sol_fon(2,1) >= 0.9999) error stop 'carbon-free layer has no residue P demand'
end program
