within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REGCA1;
model REGCA1IqRateLimitNeg
  "REGCA1's reactive current rate limit Iqrmin bounds the fall of the injected reactive current at Iqrmin with an initial reactive power below zero"
  extends OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.BaseClasses.SMIBREECA1(
    pqflag=false,
    Kqv=2,
    vref0=0.3,
    Xf=0.1,
    constantLoad(v_0=0.985240136, angle_0=-0.010093613),
    gENCLS(P_0=10018263.66, Q_0=14759960.84),
    wind(
      v_0=0.98,
      Q_0=-1107240.699,
      angle_0=0.07286857985,
      RenewableGenerator(Iqrmax=1, Iqrmin=-1)));
  annotation (experiment(
      StopTime=4,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The same test as
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REGCA1.REGCA1IqRateLimit\">REGCA1IqRateLimit</a>, with GEN1
scheduled at 0.98 pu: the initial reactive power of
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1\">REGCA1</a> is -1.1 Mvar, below zero.
</p>
<p>
As in PSS/E 36.2.1, with an initial reactive power below zero the fall of the injected reactive current is bounded
at <code>Iqrmin</code> and its rise is not bounded: <code>Iqrmax</code> has no effect. When the fault is applied the current
falls at 1 pu/s (<code>Iqrmin</code>); it then rises during the fault with no bound (up to about 2 pu/s in PSS/E) while the
command is above it, and falls at 1 pu/s again just after the fault is cleared. The limit therefore shows as a fall at 1 pu/s
in two segments, while <code>Iqrmin</code> is active, and not throughout the run. Before the fix the current was bounded at
<code>Iqrmax/Tg</code> and <code>Iqrmin/Tg</code>, in the opposite directions. The PSS/E twin is the unit test
<code>ut_regca1_iqneg</code>.
</p>
<p>
Simulate for 4 s and plot <code>wind.RenewableGenerator.integrator.y</code> (the reactive current, absorbed positive) and
<code>wind.RenewableGenerator.Iqcmd</code>.
</p>
</html>"));
end REGCA1IqRateLimitNeg;
