program test_profile
    use parm
    use ieee_arithmetic
    implicit none
    character(24) :: scenario
    integer :: i, j
    real, allocatable :: original(:,:)
    call get_command_argument(1, scenario)
    verbose = .false.
    numsl = 4
    numOFE = 2
    if (scenario == 'single') then
        numOFE = 1
        numsl = 1
    end if
    numYears=1
    mxnp=1
    nfdb=1
    mno=1
    mapest=1
    mafert=1
    mautof=1
    numCrop=1
    call allocateParameters()
    iofe = numOFE
    simulationYear=1
    simulationMonth=1
    simulationDay=1
    stopBehavior=2
    nFixation = 1.0
    Wstress = 1.0
    Tstress = 1.0
    Nstress = 1.0
    Pstress = 1.0
    surfaceFlow = 1.0
    sedimentYieldOFE = 1.0
    runoffNO3 = 1.0
    sedimentOrgN = 1.0
    runoffLabileP = 1.0
    sedimentMinP = 1.0
    sedimentOrgP = 1.0
    tileDrainFlow = 1.0
    tileDrainNO3 = 1.0
    tileDrainLabileP = 1.0
    surfaceResidue = 1.0
    bottomDepth = 1.0
    dryBulkDensity = 1.0
    soilPorosity = 1.0
    soilCarbon = 1.0
    soilResidue = 1.0
    soilTemperature = 1.0
    soilWaterPA = 1.0
    verticalFlow = 1.0
    lateralFlow = 1.0
    sol_no3 = 1.0
    sol_nh4 = 1.0
    sol_fon = 1.0
    sol_aorgn = 1.0
    sol_orgn = 1.0
    uptakeNO3 = 1.0
    denitrification = 1.0
    verticalNO3 = 1.0
    lateralNO3 = 1.0
    uptakeLabileP = 1.0
    sol_labp = 1.0
    sol_actp = 1.0
    sol_stap = 1.0
    sol_fop = 1.0
    soilActOrgP = 1.0
    soilStaOrgP = 1.0
    verticalLabileP = 1.0
    lateralLabileP = 1.0

    do j=1,numOFE
        do i=1,numsl
            soilThickness(i,j) = i*j
            bottomDepth(i,j) = j*i*(i+1)/2
        end do
    end do
    original = bottomDepth
    select case (scenario)
    case ('valid')
    case ('single','deepest')
        bottomDepth(numsl,iofe) = -1
    case ('first-ofe')
        iofe = 1
        bottomDepth(1,iofe) = -1
    case ('donor')
        soilCarbon(1,iofe) = -1
        soilCarbon(2,iofe) = 5
        sol_actp(1,iofe) = -1.
        sol_stap(1,iofe) = -1.
        sol_orgn(1,iofe) = -1.
        sol_actp(2,iofe) = 1000.0000001_real64
        sol_stap(2,iofe) = 5000.0000001_real64
        sol_orgn(2,iofe) = 3000.0000001_real64
    case ('adjacent')
        bottomDepth(1:2,iofe) = ieee_value(0.0,ieee_quiet_nan)
    case ('conflict')
        bottomDepth(1,iofe) = 0
        soilThickness(1,iofe) = 10
    case ('duplicate')
        bottomDepth(2,iofe) = bottomDepth(1,iofe)
    case ('upper-conflict')
        bottomDepth(1,iofe) = 900
        bottomDepth(numsl,iofe) = -1
    case ('unrecoverable')
        bottomDepth(numsl,iofe) = -1
        soilThickness(numsl,iofe) = 0
    case ('missing-donor')
        soilCarbon(numsl,iofe) = -1
    case ('invalid-index')
        iofe = numOFE+1
    case default
        error stop 'unknown case'
    end select
    call checkChemicalSimulationHealth()
    if (scenario == 'valid') then
        if (stopCondition /= 1) error stop 'valid profile rejected'
    else
        if (stopCondition /= 2) error stop 'invalid profile missed'
        call repairChemicalSimulation()
    end if
    call checkChemicalSimulationHealth()
    if (stopCondition /= 1) error stop 'profile still unhealthy'
    if (scenario == 'donor' .and. soilCarbon(1,iofe) /= 5) error stop 'donor mismatch'
    if (scenario == 'donor') then
        if (sol_actp(1,iofe) /= 1000.0000001_real64) error stop 'active P donor lost precision'
        if (sol_stap(1,iofe) /= 5000.0000001_real64) error stop 'stable P donor lost precision'
        if (sol_orgn(1,iofe) /= 3000.0000001_real64) error stop 'stable N donor lost precision'
    end if
    if (.not.all(ieee_is_finite(bottomDepth))) error stop 'nonfinite depth'
    if (any(bottomDepth /= original)) error stop 'depth mismatch'
end program test_profile
