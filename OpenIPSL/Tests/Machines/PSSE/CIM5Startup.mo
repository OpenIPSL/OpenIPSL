within OpenIPSL.Tests.Machines.PSSE;
model CIM5Startup "PSSE CIM5 induction motor at bus SHUNT of the SMIB test system, out of service at first and started from standstill"
  extends OpenIPSL.Tests.Machines.PSSE.CIM5(
    gENCLS(P_0=10017115.6303745, Q_0=8006544.03828815),
    constantLoad(v_0=0.991993544450413, angle_0=-0.0100577782786794),
    SHUNT(v_0=0.995984178212487, angle_0=-0.0050086762642095),
    FAULT(v_0=0.995984178212487, angle_0=-0.0050086762642095),
    gENSAL(
      P_0=40000000,
      Q_0=5416582.0366202,
      v_0=1,
      angle_0=0.0706207995986839),
    motor(
      v_0=0.995984178212487,
      angle_0=-0.0050086762642095,
      Sup=true));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The network and the motor of <a href=\"modelica://OpenIPSL.Tests.Machines.PSSE.CIM5\">Tests.Machines.PSSE.CIM5</a>.
That test has the motor in service and running at the start; here it is out of service until t = 0 and then starts from
standstill (<code>Sup = true</code>) against the same load torque. The power flow data is therefore that of the network
without the motor. The fault of the network occurs at 2 s.</p>
<h4>Why this test exists</h4>
<p>No test started a <code>CIM5</code> or <code>CIM6</code> motor from standstill, so the missing initial values of
<code>Epr</code>, <code>Epi</code>, <code>Ekr</code> and <code>Eki</code> (OpenIPSL/OpenIPSL#485) went unnoticed: each
tool chose its own, and the motor accelerated differently in each. With the four states starting at zero, Dymola,
OpenModelica and Wolfram System Modeler give the same start-up. Against PSS/E 36.2.1 (<code>CIM5BL</code> with its
load out of service in the power flow, switched in at t = 0, step 0.25 ms) the slip differs by at most 0.0062.</p>
<h4>What to plot</h4>
<ul>
<li><code>motor.s</code>: falls from 1 to its running value.</li>
<li><code>motor.Epr</code> and <code>motor.Epi</code>: start at zero.</li>
<li><code>SHUNT.v</code>: depressed while the motor draws its starting current.</li>
</ul>
</html>"));
end CIM5Startup;
