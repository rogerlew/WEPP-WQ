
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
!!
!!    ~ ~ ~ CODE DOCUMENTATION ~ ~ ~
!!    -----------------------------------------------------------------------
!!    description       |yyyy-mm        |names
!!    -----------------------------------------------------------------------
!!    Original Code     |2022-01        |Ryan McGehee
!!    -----------------------------------------------------------------------
!!
!!    RPM Code Notes:
!!    + uses free-source-format (132 character maximum per line)
!!    + search 'stopBehavior' to control how invalid values are handled in the simulation
!!    + this only 'repairs' some values, and it does so rather crudely
!!    + more variables can be supported over time with more intelligent repair mechanisms
!!
!!    ~ ~ ~ PURPOSE ~ ~ ~
!!    This subroutine attempts to fix the most important WEPP-WQ arrays as non-intrusively as possible.
!!
!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

SUBROUTINE repairChemicalSimulation

    !! Load parameter module
    USE parm
    USE ieee_arithmetic, ONLY: ieee_is_finite
    USE iso_fortran_env, ONLY: real64, error_unit
    REAL :: previous, depth
    REAL(real64) :: expected
    LOGICAL :: needsGeometry

    !! Print status update
    IF (verbose .EQV. .TRUE.) WRITE (*,*) "        Repairing Chemical Simulation"

    !! Reset the stop condition
    stopCondition = 0

    !!! -------------------- HANDLE SCALAR VALUES -------------------- !!!

    CALL validateProfileIndices()
    IF (simulationYear < 0 )                                ERROR STOP 'The variable "simulationYear" cannot be repaired.'
    IF (simulationMonth < 1 .OR. simulationMonth > 12)      ERROR STOP 'The variable "simulationMonth" cannot be repaired.'
    IF (simulationDay < 1 .OR. simulationDay > 366)         ERROR STOP 'The variable "simulationDay" cannot be repaired.'


    !!! -------------------- HANDLE 1-D ARRAY VALUES -------------------- !!!

    IF (nFixation(iofe) < 0.0 .OR. ISNAN(nFixation(iofe)))					nFixation(iofe) = 0.0
    IF (Wstress(iofe) < 0.0 .OR. ISNAN(Wstress(iofe)))                      Wstress(iofe) = 0.0
    IF (Tstress(iofe) < 0.0 .OR. ISNAN(Tstress(iofe)))                      Tstress(iofe) = 0.0
    IF (Nstress(iofe) < 0.0 .OR. ISNAN(Nstress(iofe)))                      Nstress(iofe) = 0.0
    IF (Pstress(iofe) < 0.0 .OR. ISNAN(Pstress(iofe)))                      Pstress(iofe) = 0.0
    IF (surfaceFlow(iofe) < 0.0 .OR. ISNAN(surfaceFlow(iofe)))              surfaceFlow(iofe) = 0.0
    IF (sedimentYieldOFE(iofe) < 0.0 .OR. ISNAN(sedimentYieldOFE(iofe)))    sedimentYieldOFE(iofe) = 0.0
    IF (runoffNO3(iofe) < 0.0 .OR. ISNAN(runoffNO3(iofe)))                  runoffNO3(iofe) = 0.0
    IF (sedimentOrgN(iofe) < 0.0 .OR. ISNAN(sedimentOrgN(iofe)))            sedimentOrgN(iofe) = 0.0
    IF (runoffLabileP(iofe) < 0.0 .OR. ISNAN(runoffLabileP(iofe)))          runoffLabileP(iofe) = 0.0
    IF (sedimentMinP(iofe) < 0.0 .OR. ISNAN(sedimentMinP(iofe)))            sedimentMinP(iofe) = 0.0
    IF (sedimentOrgP(iofe) < 0.0 .OR. ISNAN(sedimentOrgP(iofe)))            sedimentOrgP(iofe) = 0.0
    IF (tileDrainFlow(iofe) < 0.0 .OR. ISNAN(tileDrainFlow(iofe)))          tileDrainFlow(iofe) = 0.0
    IF (tileDrainNO3(iofe) < 0.0 .OR. ISNAN(tileDrainNO3(iofe)))            tileDrainNO3(iofe) = 0.0
    IF (tileDrainLabileP(iofe) < 0.0 .OR. ISNAN(tileDrainLabileP(iofe)))    tileDrainLabileP(iofe) = 0.0
    IF (surfaceResidue(iofe) < 0.0 .OR. ISNAN(surfaceResidue(iofe)))        surfaceResidue(iofe) = 0.0


    !!! -------------------- HANDLE 2-D ARRAY VALUES -------------------- !!!

    previous = 0.0
    needsGeometry = .FALSE.
    DO sl = 1,numsl
        depth = bottomDepth(sl,iofe)
        IF (.NOT. ieee_is_finite(depth)) THEN
            needsGeometry = .TRUE.
        ELSE IF (depth <= 0.0) THEN
            needsGeometry = .TRUE.
        END IF
    END DO
    expected = 0.0_real64
    DO sl = 1,numsl
        depth = bottomDepth(sl,iofe)
        IF (.NOT. ieee_is_finite(depth)) depth = 0.0
        IF (needsGeometry) THEN
            IF (.NOT. ALLOCATED(soilThickness)) CALL fail('missing soilThickness')
            IF (sl > SIZE(soilThickness,1) .OR. iofe > SIZE(soilThickness,2)) CALL fail('missing soilThickness')
            IF (.NOT. ieee_is_finite(soilThickness(sl,iofe))) CALL fail('nonfinite soilThickness')
            IF (soilThickness(sl,iofe) <= 0.0) CALL fail('nonpositive soilThickness')
            expected = expected + REAL(soilThickness(sl,iofe),real64)
            IF (expected > HUGE(depth)) CALL fail('bottomDepth overflow')
            IF (depth <= 0.0) THEN
                depth = REAL(expected)
                bottomDepth(sl,iofe) = depth
            ELSE
                ! Permit rounding of host metre-to-mm conversions and cumulative sums.
                IF (ABS(expected-depth) > (sl+2.0_real64)*EPSILON(depth)*expected) &
                    CALL fail('bottomDepth disagrees with soilThickness')
            END IF
        END IF
        IF (depth <= previous) CALL fail('bottomDepth must increase')
        previous = depth
        IF (dryBulkDensity(sl,iofe) < 0.0 .OR. ISNAN(dryBulkDensity(sl,iofe)))      dryBulkDensity(sl,iofe) = 1.26
        CALL repairFromBelow(soilPorosity, 'soilPorosity')
        CALL repairFromBelow(soilCarbon, 'soilCarbon')
        CALL repairFromBelow(soilResidue, 'soilResidue')
        IF (soilTemperature(sl,iofe) < 0.0 .OR. ISNAN(soilTemperature(sl,iofe)))    soilTemperature(sl,iofe) = avgAnnualAirTemp
        CALL repairFromBelow(soilWaterPA, 'soilWaterPA')
        IF (verticalFlow(sl,iofe) < 0.0 .OR. ISNAN(verticalFlow(sl,iofe)))          verticalFlow(sl,iofe) = 0.0
        IF (lateralFlow(sl,iofe) < 0.0 .OR. ISNAN(lateralFlow(sl,iofe)))            lateralFlow(sl,iofe) = 0.0
        CALL repairFromBelow(sol_no3, 'sol_no3')
        CALL repairFromBelow(sol_nh4, 'sol_nh4')
        CALL repairFromBelow(sol_fon, 'sol_fon')
        CALL repairFromBelow(sol_aorgn, 'sol_aorgn')
        CALL repairFromBelow(sol_orgn, 'sol_orgn')
        IF (uptakeNO3(sl,iofe) < 0.0 .OR. ISNAN(uptakeNO3(sl,iofe)))                uptakeNO3(sl,iofe) = 0.0
        IF (denitrification(sl,iofe) < 0.0 .OR. ISNAN(denitrification(sl,iofe)))    denitrification(sl,iofe) = 0.0
        IF (verticalNO3(sl,iofe) < 0.0 .OR. ISNAN(verticalNO3(sl,iofe)))            verticalNO3(sl,iofe) = 0.0
        IF (lateralNO3(sl,iofe) < 0.0 .OR. ISNAN(lateralNO3(sl,iofe)))              lateralNO3(sl,iofe) = 0.0
        IF (uptakeLabileP(sl,iofe) < 0.0 .OR. ISNAN(uptakeLabileP(sl,iofe)))        uptakeLabileP(sl,iofe) = 0.0
        CALL repairFromBelow(sol_labp, 'sol_labp')
        CALL repairMineralPFromBelow(sol_actp, 'sol_actp')
        CALL repairMineralPFromBelow(sol_stap, 'sol_stap')
        CALL repairFromBelow(sol_fop, 'sol_fop')
        CALL repairFromBelow(soilActOrgP, 'soilActOrgP')
        CALL repairFromBelow(soilStaOrgP, 'soilStaOrgP')
        IF (verticalLabileP(sl,iofe) < 0.0 .OR. ISNAN(verticalLabileP(sl,iofe)))    verticalLabileP(sl,iofe) = 0.0
        IF (lateralLabileP(sl,iofe) < 0.0 .OR. ISNAN(lateralLabileP(sl,iofe)))      lateralLabileP(sl,iofe) = 0.0
    ENDDO

CONTAINS

    SUBROUTINE fail(reason)
        CHARACTER(*), INTENT(IN) :: reason
        WRITE(error_unit,'(a,i0,a,i0,2a)') 'Cannot repair OFE ', iofe, ', layer ', sl, ': ', reason
        ERROR STOP 1
    END SUBROUTINE fail

    SUBROUTINE repairFromBelow(values, name)
        REAL, INTENT(INOUT) :: values(:,:)
        CHARACTER(*), INTENT(IN) :: name
        INTEGER :: donor
        donor = MIN(sl+1, numsl)
        values(sl,iofe) = REAL(repairedValue(REAL(values(sl,iofe),real64), REAL(values(donor,iofe),real64), name))
    END SUBROUTINE repairFromBelow

    SUBROUTINE repairMineralPFromBelow(values, name)
        REAL(real64), INTENT(INOUT) :: values(:,:)
        CHARACTER(*), INTENT(IN) :: name
        INTEGER :: donor
        donor = MIN(sl+1, numsl)
        values(sl,iofe) = repairedValue(values(sl,iofe), values(donor,iofe), name)
    END SUBROUTINE repairMineralPFromBelow

    REAL(real64) FUNCTION repairedValue(current, donor, name) RESULT(value)
        REAL(real64), INTENT(IN) :: current, donor
        CHARACTER(*), INTENT(IN) :: name
        value = current
        IF (ieee_is_finite(current)) THEN
            IF (current >= 0.0) RETURN
        END IF
        IF (sl >= numsl) CALL fail(name//' has no lower layer')
        IF (.NOT. ieee_is_finite(donor)) CALL fail(name//' has nonfinite donor')
        IF (donor < 0.0) CALL fail(name//' has negative donor')
        value = donor
    END FUNCTION repairedValue
END SUBROUTINE repairChemicalSimulation

