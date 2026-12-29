within OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1;
model WTDTA1LoadChange "A change of load moves the shaft of WTDTA1"
  extends WTDTA1ShaftOscillation(pwFault(t1=100, t2=101), constantLoad(
      d_P=0.5,
      t1=2,
      d_t=3));
  annotation (experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1.WTDTA1ShaftOscillation\">WTDTA1ShaftOscillation</a> with a change
of load in place of the fault: 50 MW and 10 Mvar of constant power are added to the load at bus LOAD at 2 s, which doubles it, and
taken off at 5 s.
</p>
<p>
The plant holds its power, so the shaft moves little: the generator speed moves by at most 1.0e-3 pu. The largest difference from
PSS/E 36.2.1 is 1.4e-5 pu. In PSS/E the event is the same change of the load's constant power part, with the data of the unit test
<code>ut_wtdta1</code>.
</p>
<p>
Simulate for 10 s and plot <code>wind.DriveTrain.wg</code>, <code>wind.DriveTrain.wt</code> and
<code>wind.RenewableGenerator.Pgen</code>.
</p>
</html>"));
end WTDTA1LoadChange;
