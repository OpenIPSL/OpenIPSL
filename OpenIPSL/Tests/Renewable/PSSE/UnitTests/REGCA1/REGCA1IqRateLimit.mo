within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REGCA1;
model REGCA1IqRateLimit
  "REGCA1's reactive current rate limit Iqrmax bounds the rise of the injected reactive current at Iqrmax with an initial reactive power above zero"
  extends OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.BaseClasses.SMIBREECA1(
    pqflag=false,
    Kqv=2,
    vref0=0.3,
    Xf=0.1,
    wind(RenewableGenerator(Iqrmax=1, Iqrmin=-1)));
  annotation (experiment(
      StopTime=4,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The rate limits <code>Iqrmax</code> and <code>Iqrmin</code> of
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.InverterInterface.REGCA1\">REGCA1</a> binding. REGCA1 and
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1\">REECA1</a> are at bus GEN1 of
<code>OpenIPSL.Tests.BaseClasses.SMIB</code> (through
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.BaseClasses.SMIBREECA1\">SMIBREECA1</a>), 40 MW at 1.0 pu
with an initial reactive power of 5.4 Mvar, with local constant Q control, Q priority, the voltage dip logic with
<code>Kqv = 2</code> and the reference voltage <code>vref0 = 0.3</code> of the reactive current injection. A fault at bus
FAULT through <code>R + jX = 0.01 + j0.1</code> pu lasts from 2 to 2.15 s. The limits are <code>Iqrmax = 1</code> and
<code>Iqrmin = -1</code> pu/s. The current limit of
<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1\">REECA1</a> clips the reactive current
command upstream of REGCA1 while the fault is on; in REGCA1 only <code>Iqrmax</code> binds, and its
current clamp <code>IOLIM</code> and the high voltage correction are inactive.
</p>
<p>
As in PSS/E 36.2.1, with an initial reactive power above zero the rise of the injected reactive current is bounded at
<code>Iqrmax</code> and its fall is not bounded, and <code>Iqrmin</code> has no effect. When the fault is applied the current
falls with the command, with no bound (up to about 38 pu/s in PSS/E), then rises at 1 pu/s while the command stays above it,
and goes on rising at 1 pu/s for a short time after the fault is cleared; the terminal voltage stays below the voltage dip
threshold after clearing, and the current then falls again, again with no bound (up to about 10 pu/s in PSS/E). The limit
therefore shows as a rise at 1 pu/s in two segments, not as a ramp throughout the run. The test <a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REGCA1.REGCA1IqRateLimitNeg\">REGCA1IqRateLimitNeg</a>
has an initial reactive power below zero.
</p>
<p>
Added with the fix of OpenIPSL issue #484: the limits were applied before the gain <code>1/Tg</code> of the lag, so that the
reactive current was bounded at <code>Iqrmax/Tg</code> and <code>Iqrmin/Tg</code>, 50 pu/s here, and in the opposite
directions: the lag holds the reactive current absorbed positive. The PSS/E twin is the unit test
<code>ut_regca1_iq</code>.
</p>
<p>
Simulate for 4 s and plot <code>wind.RenewableGenerator.integrator.y</code> (the reactive current, absorbed positive) and
<code>wind.RenewableGenerator.Iqcmd</code>.
</p>
</html>"));
end REGCA1IqRateLimit;
