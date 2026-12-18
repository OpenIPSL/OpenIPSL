within OpenIPSL.Tests.Loads.PSSE;
model LoadBusFault "Bolted fault at the load bus: P as constant current, Q as constant admittance"
  extends OpenIPSL.Tests.BaseClasses.SMIB(pwFault(t1=1000, t2=1001));
  OpenIPSL.Electrical.Machines.PSSE.GENROU gENROU(
    Tpd0=5,
    Tppd0=0.07,
    Tpq0=0.9,
    Tppq0=0.09,
    D=0,
    Xd=1.84,
    Xq=1.75,
    Xpd=0.41,
    Xpq=0.6,
    Xppd=0.2,
    Xl=0.12,
    S10=0.11,
    S12=0.39,
    angle_0=0.0706207995986839,
    Xppq=0.2,
    R_a=0,
    Xpp=0.2,
    H=4.28,
    M_b=100000000,
    P_0=40000000,
    Q_0=5416582,
    v_0=1) annotation (Placement(transformation(extent={{-88,-20},{-48,20}})));
  OpenIPSL.Electrical.Events.PwFault loadFault(
    R=C.eps,
    X=C.eps,
    t1=2,
    t2=2.15) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={-28,-62})));
equation
  connect(gENROU.PMECH, gENROU.PMECH0) annotation (Line(points={{-92,10},{-100,10},{-100,26},{-42,26},{-42,10},{-46,10}},
                                                     color={0,0,127}));
  connect(gENROU.EFD, gENROU.EFD0) annotation (Line(points={{-92,-10},{-100,-10},{-100,-30},{-42,-30},{-42,-10},{-46,-10}},
                                                     color={0,0,127}));
  connect(gENROU.p, GEN1.p)
    annotation (Line(points={{-48,0},{-30,0}}, color={0,0,255}));
  connect(loadFault.p, LOAD.p) annotation (Line(points={{-28,-50.3333},{-28,-40},{0,-40},{0,0}}, color={0,0,255}));
  assert(time < 5 or LOAD.v > 0.9, "The voltage of the load bus has not recovered from the fault");
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The PSS&reg;E load through a bolted fault at its own bus, from 2 s to 2.15 s, on
<a href=\"modelica://OpenIPSL.Tests.BaseClasses.SMIB\">SMIB</a>, the network of the library's PSS&reg;E tests, with the
machine of <a href=\"modelica://OpenIPSL.Tests.Machines.PSSE.GENROU\">Tests.Machines.PSSE.GENROU</a>. The fault of
<code>SMIB</code> at bus <code>FAULT</code> is moved past the end of the run. The load uses
<code>characteristic = 2</code>, the one of PSS&reg;E, its active power is converted to constant current and its
reactive power to constant admittance.</p>
<h4>Why this test exists</h4>
<p>A load that is written for its power, <code>P = vr*ir + vi*ii</code>, has equations that hold for any current
at zero voltage. After the fault the simulation could then stay at zero voltage with no message. With
<code>LoadBusFaultConstantPower</code> the run stopped at the fault instead. PSS&reg;E 36.2.1 recovers in both
cases. From 5 s on, an assertion stops the run with an error when the voltage of the load bus is not above 0.9 pu,
so that this test and those that extend it fail when the load does not recover.</p>
<h4>What to plot</h4>
<ul>
<li><code>LOAD.v</code>: zero during the fault, back to about 0.99 pu after it.</li>
<li><code>gENROU.SPEED</code>: the swing after the fault.</li>
<li><code>constantLoad.P</code> and <code>constantLoad.Q</code>: the consumption of the load.</li>
</ul>
</html>"));
end LoadBusFault;
