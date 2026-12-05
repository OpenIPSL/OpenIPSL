within OpenIPSL.Electrical.Controls.PSSE.Relays.BaseClasses;
model VoltageMagnitude "Bus voltage magnitude at a zero-current pin"
  OpenIPSL.Interfaces.PwPin p "Monitored bus"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  Modelica.Blocks.Interfaces.RealOutput V "Voltage magnitude (pu)"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
equation
  p.ir = 0.0;
  p.ii = 0.0;
  V = sqrt(p.vr*p.vr + p.vi*p.vi);
  annotation (Icon(graphics={Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,255}), Text(extent={{-80,40},{80,-40}}, textString="|V|")}));
end VoltageMagnitude;
