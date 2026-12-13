#!/usr/bin/env wolframscript
(* ::Package:: *)

(* Wolfram System Modeler script of the application case OpenIPSL.Examples.LinearizationWithDelays.
   Instructions: OpenIPSL.Examples.LinearizationWithDelays.Readme.SystemModeler.

   Run it from a command prompt with
     wolframscript -file LinearizationWithDelays.wls C:/path/to/OpenIPSL/package.mo C:/path/to/a/work/folder
   The run takes about 7 minutes. The figures are written as PNG files to the work folder. The notebook
   LinearizationWithDelays.nb of this folder has the same steps, one by one, and shows the figures. *)

Needs["WSMLink`"];

(* 0. OpenIPSL and the folder where the files of this script are written. *)
If[Length[$ScriptCommandLine] >= 3,
  openipslPackage = $ScriptCommandLine[[2]]; workFolder = $ScriptCommandLine[[3]]];
If[!StringQ[openipslPackage], openipslPackage = "C:/path/to/OpenIPSL/package.mo"];
If[!StringQ[workFolder], workFolder = "C:/path/to/a/work/folder"];
stopScript[] := If[Length[$ScriptCommandLine] >= 1, Exit[1], Abort[]];
If[!FileExistsQ[openipslPackage], Print["Stopped: there is no file ", openipslPackage, "."]; stopScript[]];
If[!DirectoryQ[workFolder], CreateDirectory[workFolder, CreateIntermediateDirectories -> True]];
Import[ExpandFileName[openipslPackage]];
pkg = "OpenIPSL.Examples.LinearizationWithDelays.";
loadModel[name_String] := Module[{m = SystemModel[name]},
  Do[If[StringQ[m["ModelName"]], Break[]]; Pause[1]; m = SystemModel[name], {60}];
  If[!StringQ[m["ModelName"]], Print["Stopped: System Modeler did not load ", name, " (OpenIPSL: ", openipslPackage, ")."];
    stopScript[]];
  m];
plotVars[sim_, vars_] := SystemModelPlot[sim, vars, PlotRange -> All, ImageSize -> 600];
oneLine[x_] := ToString[NumberForm[x, 6, NumberFormat -> (If[#3 === "", #1, #1 <> "e" <> #3] &)]];
printTable[t_] := Print[If[$Notebooks, t, ToString[t /. x_Real :> oneLine[x], OutputForm, PageWidth -> Infinity]]];
show[name_String, g_] := (If[$Notebooks, Print[g]];
  Export[FileNameJoin[{workFolder, name <> ".png"}], g]);
modes[a_] := Module[{ev = SortBy[Select[Eigenvalues[N[a]], Abs[#] > 1*^-9 &], -Re[#] &]},
  Prepend[{Re[#], Im[#], Abs[Im[#]]/(2 Pi), -Re[#]/Abs[#]} & /@ ev,
    {"Real part (1/s)", "Imag. part (rad/s)", "Frequency (Hz)", "Damping ratio"}]];

(* 1. Time simulation of the two variants of the plant: fixed delay and Pade approximation. *)
compare = SystemModelSimulate[loadModel[pkg <> "CompareDelayVariants"]];
show["CompareDelayVariants_PMECH", plotVars[compare, {"plantFixedDelay.PMECH", "plantPadeDelay.PMECH"}]];
show["CompareDelayVariants_difference", plotVars[compare, {"dPMECH.y", "dSPEED.y"}]];

(* 2. The operating point: the initial values of each plant, with the machine speed moved by 1e-9 pu. At the initial
   values themselves the speed error of the governor is exactly zero, at the edge of its deadband (db = 0), where
   System Modeler takes the slope of the deadband as 0: the linear model would then miss the governor's response to
   the speed (see the Readme). *)
padePlant = loadModel[pkg <> "PlantPadeDelay"];
fixedPlant = loadModel[pkg <> "PlantFixedDelay"];
operatingPoint[plant_] := Module[{run, names},
  run = SystemModelSimulate[plant, All, {0, 1}];
  names = plant["StateVariables"] /. QuantityVariable[v_, _] :> v;
  {{#, run[#, 0.] + If[# === "gENROU.w", 1.*^-9, 0.]} & /@ names, {{"dP", 0.}}}];

(* 3. Linearization of the variant with a fixed delay. The symbolic method fails; the numeric method returns a
   linear model without the delay loop: the delay has no linearization. *)
linFixed = SystemModelLinearize[fixedPlant, operatingPoint[fixedPlant], Method -> "NumericDerivative"];
Print["Fixed delay: ", Length[Normal[linFixed][[1]]], " states"];
printTable[TableForm[modes[Normal[linFixed][[1]]]]];

(* 4. Linearization of the variant with the Pade approximation: input dP, outputs PELEC, PMECH and SPEED
   (System Modeler orders the outputs by name, as OpenModelica does). *)
linPade = SystemModelLinearize[padePlant, operatingPoint[padePlant], Method -> "NumericDerivative"];
Print["Pade approximation: ", Length[Normal[linPade][[1]]], " states"];
printTable[TableForm[modes[Normal[linPade][[1]]]]];

(* 5. The linear model as a record that extends Data.LinearModel, and LinearVsNonlinear with that record. *)
mo[x_?NumericQ] := ToString[CForm[N[x]]];
mo[x_String] := "\"" <> x <> "\"";
mo[x_List] := "{" <> StringRiffle[mo /@ x, ", "] <> "}";
recordText[name_String, lin_] := Module[{a, b, c, d, uNames, yNames, xNames},
  {a, b, c, d} = Normal[lin][[1 ;; 4]];
  {uNames, yNames, xNames} = Map[ToString, Last[lin][[2]], {2}];
  StringJoin[
    "  record ", name, " \"Linear model obtained with System Modeler\"\n",
    "    extends ", pkg, "Data.LinearModel(nx=", ToString[Length[a]], ", nu=", ToString[Length[uNames]],
    ", ny=", ToString[Length[yNames]], ",\n",
    "      A=", mo[a], ",\n      B=", mo[b], ",\n      C=", mo[c], ",\n      D=", mo[d], ",\n",
    "      xNames=", mo[xNames], ", uNames=", mo[uNames], ", yNames=", mo[yNames], ");\n",
    "  end ", name, ";\n"]];
loadText[name_String, body_String] := Module[{file = FileNameJoin[{workFolder, name <> ".mo"}]},
  Export[file, StringJoin["model ", name, "\n", body,
    "  annotation (experiment(StopTime=20, Interval=0.001, Tolerance=1e-06));\n", "end ", name, ";\n"], "Text"];
  Import[file];
  loadModel[name]];
linVsNonlin = SystemModelSimulate[loadText["WSMLinearVsNonlinear", StringJoin[
  recordText["WSMPlantPadeDelayLinear", linPade],
  "  extends ", pkg, "LinearVsNonlinear(redeclare WSMPlantPadeDelayLinear linearData);\n"]]];
Do[show["LinearVsNonlinear_" <> s[[1]], plotVars[linVsNonlin,
    {"plantFixedDelay." <> s[[1]], "plantPadeDelay." <> s[[1]], "yLinear[" <> ToString[s[[2]]] <> "].y"}]],
  {s, {{"SPEED", 1}, {"PMECH", 2}, {"PELEC", 3}}}];

(* 6. The largest differences over the run, sampled every 1 ms. *)
times = Range[0., 20., 0.001];
maxDiff[sim_, v1_, v2_] := Max[Abs[sim[v1, times] - sim[v2, times]]];
printTable[TableForm[Table[{s[[1]],
      maxDiff[compare, "plantFixedDelay." <> s[[1]], "plantPadeDelay." <> s[[1]]],
      maxDiff[linVsNonlin, "plantPadeDelay." <> s[[1]], "yLinear[" <> ToString[s[[2]]] <> "].y"]},
    {s, {{"SPEED", 1}, {"PMECH", 2}, {"PELEC", 3}}}],
  TableHeadings -> {None, {"Output", "Max |fixed - Pade| (pu)", "Max |Pade - linear| (pu)"}}]];

(* 7. The plant with a deadband of 0.0006 pu. The steady state is in the middle of the deadband, where its slope is zero:
   the linear model has no governor response to the speed, and holds while the speed stays within the deadband. *)
deadbandPlant = loadText["WSMPlantDeadband", "  extends " <> pkg <> "PlantPadeDelay(gGOV1(db=0.0006));\n"];
linDeadband = SystemModelLinearize[deadbandPlant, operatingPoint[deadbandPlant], Method -> "NumericDerivative"];
Print["Deadband of 0.0006 pu: ", Length[Normal[linDeadband][[1]]], " states"];
printTable[TableForm[modes[Normal[linDeadband][[1]]]]];

(* 8. The table of the Readme: the nonlinear plant with the deadband against the two linear models, for four load steps. *)
deadbandModel = loadText["WSMDeadband", StringJoin[
  recordText["WSMPlantDeadbandLinear", linDeadband], recordText["WSMPlantPadeDelayLinear", linPade],
  "  extends ", pkg, "LinearVsNonlinearDeadband(redeclare WSMPlantDeadbandLinear dataDeadband,\n",
  "    redeclare WSMPlantPadeDelayLinear dataNoDeadband);\n"]];
steps = {0.1, 0.3, 0.5, 1.0};
deadband = SystemModelSimulate[deadbandModel, 20, <|"ParameterValues" -> {"dPstep" -> #}|>] & /@ steps;
printTable[TableForm[MapThread[{#1, #2["largestSpeed", 20.], 100 #2["errorDeadband", 20.], 100 #2["errorNoDeadband", 20.],
      #2["ratioPMECH", 20.]} &, {steps, deadband}],
  TableHeadings -> {None, {"dPstep (pu)", "Largest speed deviation (pu)", "SPEED error, linear with deadband (%)",
    "SPEED error, linear without (%)", "PMECH swing / linear without deadband"}}]];
Do[show["Deadband_" <> s[[1]], plotVars[deadband[[2]],
    {"yNonlinear[" <> s[[2]] <> "]", "yDeadband.y[" <> s[[2]] <> "]", "yNoDeadband.y[" <> s[[2]] <> "]"}]],
  {s, {{"SPEED", "1"}, {"PMECH", "2"}}}];
