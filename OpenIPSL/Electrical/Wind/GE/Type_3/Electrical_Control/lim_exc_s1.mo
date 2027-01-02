within OpenIPSL.Electrical.Wind.GE.Type_3.Electrical_Control;
model lim_exc_s1 "Exciter limiter model for wind machine"
  extends Modelica.Blocks.Icons.Block;
  parameter Types.PerUnit xiqmin=1;
  parameter Types.PerUnit xiqmax=1;
  parameter Integer typpe=1
      annotation (Evaluate=true, choices(
      choice=0,
      choice=1,
      choice=2));
  parameter Types.PerUnit dEfd(min=Modelica.Constants.eps)=1e-3
    "Type 1: beyond a limit the outward rate falls to zero over this range of the excitation voltage";
  Modelica.Blocks.Interfaces.RealInput Efd "Type 1: excitation voltage before its limits"
    annotation (Placement(
      transformation(
        extent={{-140.0,40.0},{-100.0,80.0}},
        origin={0.0,18.0}),
      iconTransformation(
        origin={0.0,0.0},
        extent={{-140.0,40.0},{-100.0,80.0}})));
  Modelica.Blocks.Interfaces.RealInput Vt "Terminal Voltage" annotation (
      Placement(
      transformation(
        extent={{-140.0,-80.0},{-100.0,-40.0}},
        origin={0.0,-18.0}),
      iconTransformation(
        origin={0.0,0.0},
        extent={{-140.0,-80.0},{-100.0,-40.0}})));
  Modelica.Blocks.Interfaces.RealOutput y
    "Type 1: rate for the integrator; type 2: limited excitation voltage" annotation (Placement(transformation(
          extent={{100,-10},{120,10}})));
  Modelica.Blocks.Interfaces.RealInput Vref "Type 1: rate of the excitation voltage; type 2: excitation voltage before its limits" annotation (
      Placement(
      transformation(
        origin={0.0,-58.0},
        extent={{-140.0,40.0},{-100.0,80.0}}),
      iconTransformation(
        origin={0.0,-58.0717},
        extent={{-140.0,40.0},{-100.0,80.0}})));
equation
  
  if typpe == 1 then  
    y = max(Vref, 0)*min(1, max(0, 1 + (Vt + xiqmax - Efd)/dEfd)) + min(Vref, 0)*min(1, max(0, 1 + (Efd - Vt - xiqmin)/dEfd))
      "Passes the rate Vref; beyond a limit its outward part falls to zero";
  elseif typpe == 2 then
    if Vref >= Vt + xiqmax then
      y = Vt + xiqmax;
    elseif Vref <= Vt + xiqmin then
      y = Vt + xiqmin;
    else
      y = Vref;
    end if;
  
  else
    y = 0 "If another type (not defined), then do nothing.";
  end if;
  annotation (
    Icon(coordinateSystem(
        extent={{-100.0,-100.0},{100.0,100.0}},
        preserveAspectRatio=true,
        grid={10,10}), graphics={Text(
          origin={-1.349,1.6286},
          extent={{-55.1519,-28.3714},{55.1519,28.3714}},
          textString="lim_exc_s1",
          fontName="Arial")}),
    Documentation(info="<html>
<p>
Limits of the excitation voltage, <code>Vt + xiqmin</code> to <code>Vt + xiqmax</code>, in two parts:
</p>
<ul>
<li><code>typpe = 1</code>, before the integrator: passes the rate <code>Vref</code>, but holds the integrator when its output
<code>Efd</code> is beyond a limit and the rate points outwards. The rate falls to zero over the range <code>dEfd</code>
beyond the limit, so that no comparison with the limit decides. A rate that points inwards passes at once.</li>
<li><code>typpe = 2</code>, after the integrator: limits the excitation voltage <code>Vref</code>.</li>
</ul>
<p>
2026-12-28: type 1 takes the voltage before the limits. It took the limited voltage before and compared it for equality with the
limit. OpenModelica did not find them equal, and the integrator ran on during a fault.
</p>
</html>"));
end lim_exc_s1;
