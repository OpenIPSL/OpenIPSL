within OpenIPSL.Examples.LinearizationWithDelays.Functions;
function varyingStates "Indices of the states of a linear model that are not constant"
  extends Modelica.Icons.Function;
  input Real A[:, size(A, 1)] "State matrix";
  input Real B[size(A, 1), :] "Input matrix";
  output Integer index[countVarying(A, B)] "Indices of the states whose rows of A and B are not all zero";
protected
  Integer k "Number of indices found";
algorithm
  k := 0;
  for i in 1:size(A, 1) loop
    if max(abs(A[i, :])) > 0 or (size(B, 2) > 0 and max(abs(B[i, :])) > 0) then
      k := k + 1;
      index[k] := i;
    end if;
  end for;
  annotation (Documentation(info="<html>
<p>
Returns the indices of the states <code>x[i]</code> of a linear model <code>der(x) = A*x + B*u</code> whose rows of
<code>A</code> and <code>B</code> are not all zero. A state whose rows are zero keeps its deviation at zero: it adds a
zero eigenvalue and changes no other. In
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.PlantPadeDelay\">PlantPadeDelay</a> there are five: the three
states of the infinite bus (<code>gENCLS.delta</code>, <code>gENCLS.omega</code>, <code>gENCLS.eq</code>) and
<code>gGOV1.gGOV1_Power.s1.x</code> and <code>gGOV1.gGOV1_Power.s7.y</code>. The analysis of Modelica_LinearSystems2 stops
when the three of the infinite bus are kept (see
<a href=\"modelica://OpenIPSL.Examples.LinearizationWithDelays.Functions.FullAnalysis\">FullAnalysis</a>). Uses only the
Modelica Standard Library.
</p>
</html>"));
end varyingStates;
