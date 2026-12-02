# MathWorks Global Student Challenge 2026: Requirements for Project #237

Verified against official pages on 2026-12-01 (see Sources). Details: `docs/literature/research_notes/Multirotor energy optimal planning review/competition_and_mathworks_models.md`.

## 1. Deadline

- Submission deadline: **March 5, 2027**. Official pages give **no time of day and no time zone**.
- Winners announced: April 20, 2027. Judging period end: not stated.
- The "1 p.m. EST" figure is unverified for this contest (see Section 11). Plan to submit early (suggested internal target: March 1, 2027) and confirm with capstones@mathworks.com.
- Both forms displayed "Form submission is currently unavailable" on 2026-12-01.

## 2. Eligibility and team rules

- Currently enrolled undergraduate or graduate student at a degree-granting institution; age 18 or older; MathWorks employees excluded; free to enter.
- Individuals or teams allowed (form team size: 1, 2, 3, 4+). One representative receives any prize.
- Project must come from the listed Project Hub categories (Drones qualifies for #237).
- Registration: separate registration form exists. The pages do not say whether registration is mandatory; the submission form has no registration-ID field.

## 3. Deliverables checklist

- [ ] Registered via the Global Student Challenge registration form (confirm status with MathWorks)
- [ ] Public GitHub repository; code and documentation in English
- [ ] README.md or index.md contains: project title, problem statement, solution approach, how MATLAB, Simulink and generative AI were used, repository structure, key results
- [ ] Repo is public and stable; third-party MathWorks code separated with its license notice (see Section 9)
- [ ] Original video, English or captioned local language
- [ ] Video covers: short problem introduction, Simulink demonstration, generative AI showcase
- [ ] Video 3 to 5 minutes (over 6 minutes will not be judged)
- [ ] Video on YouTube (BiliBili is China only), publicly viewable
- [ ] Video title includes **#GlobalStudentChallenge2026**
- [ ] Submission form (Global Student Challenge version) completed by the deadline: GitHub link, YouTube link, generative AI tool type, terms accepted
- [ ] No separate written report required (README serves this role)
- [ ] Repo and video frozen after submission

## 4. Judging rubric (100 points)

| Criterion | Points |
|---|---|
| Depth of the solution | 20 |
| Generative AI usage | 20 |
| Real-world applicability | 15 |
| Novelty | 15 |
| Quality of code, models, and documentation | 15 |
| Creativity and originality of the video | 15 |

Tiebreak: depth, then real-world applicability, then novelty. Matches the student's summary.

## 5. Generative AI documentation requirements

- Any AI tools allowed; document use in the README/index.md; scored on how "meaningfully" AI supported the workflow or solution (no further definition published).
- From the Project Hub GenAI guidelines: understand, test and verify every AI-generated line; check against MathWorks documentation and correct toolboxes; be ready to explain or modify code; acknowledge non-trivial AI contributions by tool and role; keep prompts/chat logs; never fabricate data or citations; do not paste confidential info into public tools.
- Untested, not understood, or non-integrated AI code can be rejected, with possible loss of rewards.
- Suggested: README section listing tools, tasks, example prompts, what was verified or corrected; keep a prompt log in the repo (no secrets).

## 6. Post-submission modification rules

- After entry, the submission "cannot be modified in any way until after the judging period is complete."
- Treat repo commits, README edits, and video edits/title changes as prohibited after submitting. Tag a release at submission.

## 7. Project #237 brief

**Energy-Optimal Trajectory Planning for Multirotor Drones.** Build an optimization-based trajectory planner that minimizes energy between initial and final points using quadrotor and battery dynamics. Listed difficulty: Master's, Doctoral.

Suggested steps (from the project README):
1. Multirotor model with airframe, motor, battery, controller (UAV Toolbox or the Simscape Multibody quadcopter model).
2. Energy objective from battery and motor parameters (ref [1]).
3. Constraints: quadrotor, motor, battery dynamics; initial/final states; battery SoC.
4. Solve with Optimization Toolbox for reference motor angular speeds.

Advanced: include arrival time in the objective; include battery state of health (SoH) as a constraint.
Reference: Schacht-Rodriguez et al. (2018), J. Intell. Robot. Syst. 91(1), 115-131. The README gives no baselines or formal expected-outcome list.

## 8. Recommended models and toolboxes

- Recommended model: **"Quadcopter Drone Model in Simscape"** (File Exchange 63580; GitHub mathworks/Quadcopter-Drone-Model-Simscape; open `Quadcopter_Drone.prj`).
- Toolboxes named by the project: Optimization Toolbox, UAV Toolbox, Simscape Multibody, Simscape Battery (background). The Simscape model also uses electrical and thermal domains (likely Simscape Electrical; unverified).
- Background links: UAV Toolbox planning-and-control examples; Four Bar Linkage Optimization in Simscape (File Exchange 62371).

## 9. Relevant MathWorks examples

| Name | Required products | URL | Possible use |
|---|---|---|---|
| Quadcopter Drone Model in Simscape | Simulink, Simscape, Multibody (others unverified) | https://www.mathworks.com/matlabcentral/fileexchange/63580-quadcopter-drone-model-in-simscape | High-fidelity plant with motor, battery, PID, path following; validation of planned trajectories |
| Model a Quadcopter Based on Parrot Minidrones (asbQuadcopter) | Aerospace Blockset, Computer Vision Toolbox, Simulink 3D Animation, Signal Processing Toolbox, Optimization Toolbox, Simulink Control Design | https://www.mathworks.com/help/aeroblks/quadcopter-project.html | Alternative airframe/control model; 3D visualization |
| Guidance Model block | UAV Toolbox | https://www.mathworks.com/help/uav/ref/guidancemodel.html | Fast reduced-order sim of tracking; no battery model |
| Plan Minimum Snap Trajectory for Quadrotor | UAV Toolbox, Navigation Toolbox | https://www.mathworks.com/help/uav/ug/plan-minimum-snap-trajectory-for-quadrotor.html | Baseline: minimum-snap trajectory to compare energy |
| multirotorFlightTrajectory | UAV Toolbox | https://www.mathworks.com/help/uav/ref/multirotorflighttrajectory.html | Baseline polynomial trajectory generation |
| Quadrotor Control Using Model Reference Adaptive Control | Simulink Control Design (plus Simscape) | https://www.mathworks.com/help/slcontrol/ug/quadrotor-control-using-model-reference-adaptive-control.html | Uses `quadcopter_package_delivery`; controller reference |
| UAV Toolbox Support Package for PX4 Autopilots | UAV Toolbox | https://www.mathworks.com/help/uav/px4-spkg.html | Optional SITL/HITL; likely out of scope |
| Simulink Support Package for Parrot Minidrones | Simulink | https://www.mathworks.com/matlabcentral/fileexchange/63318-simulink-support-package-for-parrot-minidrones | Optional hardware only |
| Crazyflie support package | None found | n/a | No official MathWorks package verified |

License note: the Simscape repo's LICENSE.md is BSD-style (keep copyright and disclaimer) with a clause that software and derivatives are licensed "solely for use in conjunction with MathWorks products." Keep MathWorks code in a separate folder with its license and state this in the README. Not legal advice.

## 10. Prizes and publication/IP

- Prizes: global 1st $2,000, 2nd $1,500; regional (APAC, AMER, EMEA) $500 each; global winners cannot also take regional awards; certificate and LinkedIn recommendation for eligible entries.
- Entrants retain IP, but grant MathWorks a perpetual, worldwide, royalty-free license to use, modify, distribute and sublicense the submission for promotional purposes, and to post descriptions. Entrant warrants originality and non-infringement.
- No clause restricting later academic publication was found. Public release of the repo/video may count as prior disclosure for some venues; check venue and Olin policy.

## 11. Discrepancies / unverified items

- **Deadline time**: student says March 5, 2027, 1 p.m. EST. Official pages say only March 5, 2027, no time or zone. The 1 p.m. EST matches the Simulink Student Challenge 2025, not this contest. Unverified; ask MathWorks.
- **Forms**: the #237 project README links to "Excellence in Innovation" signup/submission forms (general Project Hub program). The Global Student Challenge has its own forms with the rubric above. Use the Global Student Challenge submission form; confirm with MathWorks.
- **Video tag**: marketing text says "include the tag"; terms say in the title. Put #GlobalStudentChallenge2026 in the title.
- **Judges** described differently (engineers and experts vs application support engineers); immaterial.
- **Rubric**: matches the student's summary.
- Unverified: whether registration is mandatory; judging period end; no FAQ or rules PDF found (terms embedded in the challenge page); required products of the Simscape model; release labels (R2026b shown on some pages) against the installed MATLAB; no UAV Toolbox package-delivery example found; no Crazyflie package found; whether repo commits count as modification.
- Web content was read via summarising fetch tools; re-read the live terms before submitting.

## 12. Sources (all accessed 2026-12-01)

- https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge.html
- https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge/submission-form.html
- https://www.mathworks.com/academia/students/competitions/student-challenge/global-student-challenge/registration-form.html
- https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub (README, via raw)
- https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Energy-Optimal%20Trajectory%20Planning%20for%20Multirotor%20Drones
- https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/wiki/Generative-AI-Guidelines
- https://github.com/mathworks/Quadcopter-Drone-Model-Simscape (README, LICENSE.md)
- https://www.mathworks.com/matlabcentral/fileexchange/63580-quadcopter-drone-model-in-simscape
- https://www.mathworks.com/help/aeroblks/quadcopter-project.html
- https://www.mathworks.com/help/uav/ref/guidancemodel.html
- https://www.mathworks.com/help/uav/ug/plan-minimum-snap-trajectory-for-quadrotor.html
- https://www.mathworks.com/help/uav/ref/multirotorflighttrajectory.html
- https://www.mathworks.com/help/slcontrol/ug/quadrotor-control-using-model-reference-adaptive-control.html
- https://www.mathworks.com/help/uav/px4-spkg.html
- https://forum.bitcraze.io/viewtopic.php?p=15194
