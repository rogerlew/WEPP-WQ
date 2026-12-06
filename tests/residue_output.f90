program residue_output
    use parm
    implicit none
    numOFE = 1
    numsl = 2
    numYears = 1
    mxnp = 1
    nfdb = 1
    mno = 1
    mafert = 1
    mapest = 1
    mautof = 1
    numCrop = 1
    verbose = .false.
    call allocateParameters
    call initializeObjects
    iofe = 1
    calendarYear = 19
    calendarMonth = 10
    allocate(pstflg(mxnp))
    pstflg = 0
    surfaceResidue = 517.625
    calendarDay = 11
    soilResidue(:,1) = [4149.875, 1.25]
    open(1111, file='daily.txt', status='replace')
    call writeChemicalOutput
    calendarDay = 12
    soilResidue(:,1) = [10753.25, 10000.0]
    call writeChemicalOutput
    close(1111)
end program
