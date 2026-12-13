within OpenIPSL.Electrical.Controls.PSSE.TG.BaseClasses.GGOV1;
block R_select "Selects the feedback signal used in GGOV1 and GGOV1DU frequency control systems"
  extends Modelica.Blocks.Icons.Block;
  parameter Integer Rselect=0 "Feedback signal for
                    governor droop" annotation (Evaluate=true, choices(
      choice=1 " 1 Electrical power",
      choice=0 " 0 None (isochronous governor)",
      choice=-1 "-1 Fuel valve stroke (true stroke)",
      choice=-2 "-2 Governor output (requested stroke)"));
  Modelica.Blocks.Interfaces.RealOutput y annotation (Placement(transformation(extent={{100,-10},{120,10}}), iconTransformation(extent = {{100, -10}, {120, 10}})));
  Modelica.Blocks.Interfaces.RealInput Pelect annotation (Placement(
        transformation(extent = {{-140, 60}, {-100, 100}}), iconTransformation(extent = {{-140, 60}, {-100, 100}})));
  Modelica.Blocks.Interfaces.RealInput ValveStroke annotation (Placement(
        transformation(extent = {{-140, -20}, {-100, 20}}), iconTransformation(
        origin={-120,0},extent={{-20,-20},{20,20}})));

  Modelica.Blocks.Interfaces.RealInput GovernorOutput annotation (Placement(
        transformation(extent = {{-140, -100}, {-100, -60}}), iconTransformation(
        origin={-120,-80},extent={{-20,-20},{20,20}})));

equation
  y = if Rselect == 1 then Pelect elseif Rselect == (-1) then ValveStroke
     elseif Rselect == (-2) then GovernorOutput else 0;
  annotation (
    Icon(coordinateSystem(
        preserveAspectRatio=true,
        extent={{-100,-100},{100,100}}), graphics={Text(
          extent={{-94,100},{-34,60}},
          textColor={0,0,127},
          textString="1"),
        Text(
          extent={{-94,20},{-34,-20}},
          textColor={0,0,127},
          textString="-1"),
        Text(
          extent={{-94,-60},{-34,-100}},
          textColor={0,0,127},
          textString="-2"),
        Ellipse(
          extent={{-26,86},{-14,74}},
          lineColor={0,0,127},
          fillColor={0,0,127},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-26,6},{-14,-6}},
          lineColor={0,0,127},
          fillColor={0,0,127},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-26,-74},{-14,-86}},
          lineColor={0,0,127},
          fillColor={0,0,127},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{44,6},{56,-6}},
          lineColor={0,0,127},
          fillColor={0,0,127},
          fillPattern=FillPattern.Solid),
        Line(points={{50,0},{100,0}}, color={0,0,127}),
        Line(points={{50,0},{-14,44}}, color={0,0,127}, thickness=0.5)}),
    Documentation(info="<html>
<p>The following documentation is adapted from
<a href=\"modelica://OpenIPSL.UsersGuide.References\">[PSSE-Models], chapter 7.12</a>:</p>
<blockquote>
<p>
This model allows the user to determine which feedback signal will be used in the droop control for GGOV1 and GGOV1DU models.
Note that the permanent droop <code>r</code> should also be set to 0 if the isochronous mode is chosen (0 is selected).
</p>
</blockquote>
<p>
The icon shows at each input the value of <code>Rselect</code> that selects it:
</p>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\">
<tr><th>Rselect</th><th>Output <code>y</code></th><th>Input</th></tr>
<tr><td>1</td><td>electrical power</td><td><code>Pelect</code></td></tr>
<tr><td>0</td><td>zero: no feedback (isochronous governor)</td><td>none</td></tr>
<tr><td>-1</td><td>fuel valve stroke (true stroke)</td><td><code>ValveStroke</code></td></tr>
<tr><td>-2</td><td>governor output (requested stroke)</td><td><code>GovernorOutput</code></td></tr>
</table>
</html>", revisions="<html>
<table cellspacing=\"1\" cellpadding=\"1\" border=\"1\"><tr>
<td><p>Reference</p></td>
<td><p>PSS&reg;E Models</p></td>
</tr>
<tr>
<td><p>Last update</p></td>
<td><p>2026-12-12</p></td>
</tr>
<tr>
<td><p>Author</p></td>
<td><p><a href=\"https://github.com/maguilerac\">@maguilerac</a>,
       <a href=\"https://github.com/marcelofcastro\">@marcelofcastro</a></p></td>
</tr>
<tr>
<td><p>Contact</p></td>
<td><p>see <a href=\"modelica://OpenIPSL.UsersGuide.Contact\">UsersGuide.Contact</a></p></td>
</tr>
</table>
</html>"),
    Diagram(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,
            100}}), graphics={Rectangle(
          lineColor={0,0,255},extent={{-100,100},{100,-100}})}));
end R_select;
