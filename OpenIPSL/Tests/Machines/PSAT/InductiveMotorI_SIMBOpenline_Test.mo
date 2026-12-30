within OpenIPSL.Tests.Machines.PSAT;
model InductiveMotorI_SIMBOpenline_Test "Simple system with line opening to test functionality of order 1 inductive motor from PSAT"
  extends Modelica.Icons.Example;
  OpenIPSL.Electrical.Machines.PSAT.MotorTypeI motorTypeI(
    Sup=0,
    angle_0=-0.02173,
    P_0=50000000,
    Q_0=28600000,
    v_0=1.0336) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={70,0})));
  OpenIPSL.Electrical.Branches.PwLine pwLine1(
    G=0,
    B=0,
    R=0.01,
    X=0.1) annotation (Placement(transformation(
        extent={{-10,-10},{10,9.99999}},
        rotation=180,
        origin={0,-20})));
  OpenIPSL.Electrical.Branches.PwLine pwLine2(
    G=0,
    B=0,
    R=0.01,
    X=0.1,
    t1=2,
    t2=3,
    opening=1) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={0,20})));
  OpenIPSL.Electrical.Buses.InfiniteBus infiniteBus(angle_0=0, v_0=1.05) annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        origin={-70,0})));
  inner OpenIPSL.Electrical.SystemBase SysData
    annotation (Placement(transformation(extent={{-100,80},{-40,100}})));
equation
  connect(infiniteBus.p, pwLine2.n) annotation (Line(
      points={{-60,0},{-40.175,0},{-40.175,20},{-9,20}},
      color={0,0,255},
      smooth=Smooth.None));
  connect(pwLine1.n, infiniteBus.p) annotation (Line(
      points={{-9,-20},{-40,-20},{-40,0},{-60,0}},
      color={0,0,255},
      smooth=Smooth.None));
  connect(pwLine2.p, motorTypeI.p) annotation (Line(
      points={{9,20},{40,20},{40,0},{60,0}},
      color={0,0,255},
      smooth=Smooth.None));
  connect(pwLine1.p, motorTypeI.p) annotation (Line(
      points={{9,-20},{40,-20},{40,1.33227e-15},{60,1.33227e-15}},
      color={0,0,255},
      smooth=Smooth.None));
  annotation (experiment(StopTime=20), Documentation(info="<html>
<p>
One of two parallel lines is open from 2 s to 3 s. <code>P_0</code>, <code>Q_0</code>, <code>v_0</code> and <code>angle_0</code> of the motor are the
operating point of its load torque with the small slip: the motor starts at a voltage <code>motorTypeI.v</code> of 1.0335 pu.
</p>
</html>"));
end InductiveMotorI_SIMBOpenline_Test;
