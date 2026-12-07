program nitrogen_partition
    use parm, only: numsl, iofe, verbose, soilTemperature, soilWater, soilWaterFC, soilWaterWP, &
        bottomDepth, soilThickness, sol_nh4, sol_no3
    use, intrinsic :: iso_fortran_env, only: real64
    implicit none
    character(len=32) :: scenario
    integer :: layer
    real :: initial(6), cold, temp, depth, water(6), kt, kn, kv, weight_n, weight_v, loss, gas, nitrate
    real(real64) :: fn, fv, total, expected_n, expected_gas, error
    numsl = 6
    allocate(soilTemperature(numsl,2), soilWater(numsl,2), soilWaterFC(numsl,2), soilWaterWP(numsl,2), &
        bottomDepth(numsl,2), soilThickness(numsl,2), sol_nh4(numsl,2), sol_no3(numsl,2))
    verbose = .false.
    cold = nearest(5.0,1.0)
    soilTemperature(:,1) = [5., cold, nearest(cold,1.0), 15., 15., 20.]
    soilTemperature(:,2) = 15.
    soilWaterFC = 100.
    soilWaterWP = 0.
    water = [100., 100., 17.5, 100., 100., 100.]
    soilWater(:,1) = water
    soilWater(:,2) = 100.
    bottomDepth = 1.
    soilThickness = 1.
    initial = [1., 0.338931203, 1., 3., 0., 2.]
    sol_nh4(:,1) = initial
    sol_nh4(:,2) = 2.
    sol_no3 = 0.
    iofe = 1
    call get_command_argument(1,scenario)
    if (scenario == 'signed') then
        soilWaterWP(2,1) = 1.
        soilWater(2,1) = 0.
    end if
    call computeNitrogenVolatilization
    if (any(sol_no3(:,2) /= 0.) .or. any(sol_nh4(:,2) /= 2.)) error stop 'wrong OFE changed'
    if (sol_nh4(1,1) /= 1. .or. sol_no3(1,1) /= 0.) error stop 'reaction at 5 C'
    if (sol_nh4(5,1) /= 0. .or. sol_no3(5,1) /= 0.) error stop 'reaction without ammonium'
    depth = 1.0 - 0.5/(0.5+exp(4.706-0.0305*0.5))
    do layer = 2, 3
        temp = soilTemperature(layer,1)
        kt = 0.41*(temp-5.)/10.
        kn = kt * min(1.,water(layer)/25.)
        kv = kt * depth * 0.15
        fn = 1._real64-exp(-real(kn,real64))
        fv = 1._real64-exp(-real(kv,real64))
        total = initial(layer)*(1._real64-exp(-real(kn,real64)-kv))
        expected_n = total * fn/(fn+fv)
        expected_gas = total * fv/(fn+fv)
        if (abs(sol_no3(layer,1)-expected_n) > 5.e-14_real64) error stop 'missing analytical nitrate'
        if (sol_nh4(layer,1) /= real(initial(layer)-total)) error stop 'combined donor withdrawal lost'
        error = real(sol_nh4(layer,1),real64)-initial(layer)+sol_no3(layer,1)+expected_gas
        if (abs(error) > spacing(initial(layer))) error stop 'partition exceeds donor precision'
        print '(a,i0,3es15.6)', 'cold layer, NH4 NO3 gas(reference) ',layer,sol_nh4(layer,1),sol_no3(layer,1),expected_gas
    end do
    do layer = 4, 6, 2
        kt = 0.41*(soilTemperature(layer,1)-5.)/10.
        kn = kt
        kv = kt*depth*0.15
        loss = initial(layer)*(1.-exp(-kn-kv))
        weight_v = 1.-exp(-kv)
        weight_n = 1.-exp(-kn)
        gas = loss * weight_v/(weight_v+weight_n)
        nitrate = loss-gas
        if (sol_nh4(layer,1) /= (initial(layer)-gas)-nitrate .or. sol_no3(layer,1) /= nitrate) &
            error stop 'ordinary reaction changed'
    end do
    iofe = 2
    call computeNitrogenVolatilization
    if (any(sol_no3(:,2) <= 0.)) error stop 'later OFE skipped'
    ! Nonzero wilting-point storage distinguishes total from plant-available water.
    soilWaterWP(:,2) = 16.
    soilWaterFC(:,2) = 32.
    soilWater(1:4,2) = [16., 18., 20., 32.]
    sol_no3(:,2) = 0.
    sol_nh4(:,2) = 2.
    call computeNitrogenVolatilization
    kt = 0.41
    kv = kt*depth*0.15
    do layer = 1, 4
        ! The selected water amounts correspond to factors 0, 0.5, 1 and 1.
        kn = kt * min(1., 0.5*(layer-1))
        loss = 2.*(1.-exp(-kn-kv))
        weight_n = 1.-exp(-kn)
        weight_v = 1.-exp(-kv)
        nitrate = loss * weight_n/(weight_n+weight_v)
        if (abs(sol_no3(layer,2)-nitrate) > 2.e-7) error stop 'nitrification moisture ramp'
    end do
end program
