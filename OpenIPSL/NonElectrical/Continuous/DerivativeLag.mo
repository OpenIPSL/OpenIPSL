within OpenIPSL.NonElectrical.Continuous;
block DerivativeLag "Derivative lag transfer function block"
  extends Modelica.Blocks.Interfaces.SISO;
  parameter Real K "Gain";
  parameter Types.Time T "Time constant";
  parameter Real y_start "Output start value"
    annotation (Dialog(group="Initialization"));
  parameter Real x_start=0 "Start value of state variable"
    annotation (Dialog(group="Initialization"));
  Modelica.Blocks.Sources.RealExpression par1(y=T)
    annotation (Placement(transformation(extent={{-80,54},{-60,74}})));
  Modelica.Blocks.Continuous.TransferFunction TF(
    initType=Modelica.Blocks.Types.Init.InitialOutput,
    x_start={x_start},
    b={K_dummy,0},
    y_start=y_start,
    a={T_dummy,1})
    annotation (Placement(transformation(extent={{-8,-10},{12,10}})));
protected
  parameter Types.Time T_dummy=if abs(T) < Modelica.Constants.eps
       then 1000 else T "Time constant of TF: T, or 1000 s when T = 0 (TF.y is then not used)";
  parameter Real K_dummy=if abs(K) < Modelica.Constants.eps
       then 1 else K "Gain of TF: K, or 1 when K = 0 (TF then keeps a defined initial state)";
  parameter Real k_out=if abs(K) < Modelica.Constants.eps
       then 0 else 1 "Factor on the output of TF: 0 when K = 0, otherwise 1";
equation
  if abs(par1.y) < Modelica.Constants.eps then
    y = u;
  else
    y = k_out*TF.y;
  end if;
  connect(TF.u, u)
    annotation (Line(points={{-10,0},{-120,0}}, color={0,0,127}));
  annotation (
Icon(graphics={Text(
          extent={{-60,82},{60,22}},
          textColor={0,0,255},
          textString="Ks"),Line(
          points={{-62,0},{66,0}},
          color={0,0,255},
          smooth=Smooth.Bezier,
          thickness=0.5),Text(
          extent={{-60,-20},{60,-80}},
          textColor={0,0,255},
          textString="1+sT")}),
    Documentation(info="<html>
<p>Derivative lag (wash-out) block with the transfer function</p>
<p>y = K s / (1 + s T) u</p>
<p>Two parameter values are handled apart:</p>
<ul>
<li>T = 0: the block passes its input through, y = u, whatever K is. This is how the PSS/E models
that set K = T bypass a wash-out stage with a zero time constant.</li>
<li>K = 0 with T &gt; 0: the output is zero, y = 0, as the transfer function gives. A gain smaller in
magnitude than <code>Modelica.Constants.eps</code> counts as zero, as it did before for the internal
gain: the true output is then smaller than the gain times the input's rate of change. The internal
transfer function runs with a gain of 1, so that its state still has a defined initial value, and its
output is multiplied by zero. <code>y_start</code> then initializes only that internal transfer function:
the block's output is zero from the start, whatever <code>y_start</code> is.</li>
</ul>
</html>"));
end DerivativeLag;
