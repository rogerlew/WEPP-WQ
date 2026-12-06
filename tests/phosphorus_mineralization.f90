program phosphorus_mineralization
    use, intrinsic :: iso_fortran_env, only: dp => real64
    use parm, only: sol_labp, sol_actp, sol_stap, pai, verbose, iofe, numsl
    implicit none
    real(dp) :: opening(3), before(3), delta(3), expected(3), external(3), residual(3)
    integer :: day

    numsl = 3
    iofe = 1
    verbose = .false.
    allocate(sol_labp(numsl,2), sol_actp(numsl,2), sol_stap(numsl,2), pai(2))
    pai = 0.
    sol_labp = 0.
    sol_actp = 0.
    sol_stap = 0.
    sol_actp(:,1) = [1024.03125, 1023.96875, 0.]
    sol_stap(:,1) = [4096., 4096., 0.]
    opening = inventory()
    before = sol_stap(:,1)
    ! Each transfer is smaller than one single-precision increment at 4096 kg/ha.
    expected = real(0.0006,dp) * [0.125_dp, -0.125_dp * real(0.1,dp), 0._dp]
    call computePhosphorusMineralization
    delta = sol_stap(:,1) - before
    if (any(abs(delta - expected) > 1.e-10_dp)) error stop 'small stable-pool transfer lost'
    if (any(abs(inventory() - opening) > 1.e-10_dp)) error stop 'one-step mineral inventory changed'

    ! Modulate the labile pool and account for the mass actually added at its storage precision.
    pai(1) = 0.04
    external = 0._dp
    do day = 1, 30 * 365
        before = sol_labp(:,1)
        sol_labp(:,1) = max(0., sol_labp(:,1) + sin(real(day) / 20.) * [1., 0.35, 0.])
        external = external + (real(sol_labp(:,1),dp) - before)
        call computePhosphorusMineralization
        if (any(sol_labp(:,1) < 0.) .or. any(sol_actp(:,1) < 0.) .or. any(sol_stap(:,1) < 0.)) &
            error stop 'negative mineral pool'
    end do
    residual = inventory() - opening - external
    print '(a,3es13.4)', '30-year per-layer residuals (kg P/ha): ', residual
    if (any(abs(residual) > 5.e-4_dp)) error stop 'long-term mineral inventory drift'
    if (any(sol_labp(:,2) /= 0.) .or. any(sol_actp(:,2) /= 0.) .or. any(sol_stap(:,2) /= 0.)) &
        error stop 'inactive OFE changed'
    iofe = 2
    pai(2) = 0.7
    sol_actp(:,2) = [10., 10., 0.]
    sol_labp(2,2) = 30.
    sol_stap(3,2) = 100.
    opening = inventory()
    call computePhosphorusMineralization
    if (sol_labp(1,2) /= 10. .or. sol_actp(1,2) /= 0. .or. sol_stap(1,2) /= 0.) &
        error stop 'two withdrawals overdrew the active pool'
    if (sol_stap(2,2) <= 0. .or. sol_labp(2,2) >= 30.) error stop 'admissible transfers were suppressed'
    if (sol_stap(3,2) >= 100. .or. sol_actp(3,2) <= 0.) error stop 'stable release was suppressed'
    if (any(abs(inventory() - opening) > 2.e-6_dp)) error stop 'high-PAI inventories changed'
contains
    function inventory() result(mass)
        real(dp) :: mass(3)
        mass = real(sol_labp(:,iofe),dp) + real(sol_actp(:,iofe),dp) + real(sol_stap(:,iofe),dp)
    end function
end program
