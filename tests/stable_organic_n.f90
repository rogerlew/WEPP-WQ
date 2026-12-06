program stable_organic_n
    use parm
    implicit none
    real(real64) :: opening(3), before(3), requested(3), inventory(3), net(3)
    integer :: day
    verbose = .false.
    numsl = 3
    numOFE = 2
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
    cmn = 0.
    rtn = 0.02
    soilTemperature = 15.
    soilWaterFC = 100.
    soilWater = 10.
    soilCarbon = 0.
    sol_no3 = 1.
    sol_orgn = 4096.
    sol_aorgn = 80.
    sol_aorgn(:,1) = [4102./49., 4090./49., 4096./49.]
    opening = real(sol_orgn(:,1),real64) + real(sol_aorgn(:,1),real64)
    before = sol_orgn(:,1)
    call computeNutrientMineralization
    requested = nStaOrgMin(:,1)
    if (requested(1) <= 0. .or. requested(2) >= 0.) error stop 'fixture lacks both transfer signs'
    if (any(abs(real(sol_orgn(:,1),real64)-before-requested) > 1.e-10_real64)) &
        error stop 'stable N stock lost a transfer'
    net = requested
    do day = 2, 39*365
        call computeNutrientMineralization
        net = net + real(nStaOrgMin(:,1),real64)
    end do
    inventory = real(sol_orgn(:,1),real64) + real(sol_aorgn(:,1),real64)
    if (any(abs(real(sol_orgn(:,1),real64)-before-net) > 1.e-8_real64)) error stop 'long-lived stable stock drift'
    if (any(sol_orgn(:,2) /= 4096.) .or. any(sol_aorgn(:,2) /= 80.)) error stop 'inactive OFE changed'
    print '(a,3es13.4)', '39-year stable-plus-active inventory changes (kg N/ha): ', inventory-opening
end program
