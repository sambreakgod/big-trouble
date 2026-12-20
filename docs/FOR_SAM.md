# Sam's first playtest

Open the project with Godot 4.3 and press F5, or use the web artifact from the pull request's Actions run. The README covers serving the extracted files. Opening index.html directly from disk can block WebAssembly loading.

1. **Check the view.** Choose Play. The selected giant should face down a road with the council on his right. Turn beside a building and check that the camera moves closer.
2. **Throw something.** Grab the nearest car. Turn towards a facade. Throw and watch for a score popup, fragments and a gap in the street.
3. **Cause trouble.** Hit a tall office repeatedly and watch the floors buckle. Stomp beside a row of cars. Use Q near several buildings and watch the combo and response level. Let attackers finish a run.
4. **Check the save.** Buy Strength in Upgrades, reload the same browser origin and check its rank. Save data uses Godot's user storage. Private browsing or clearing site data can lose it.
5. **Try Sandbox.** Switch military off, increase size and change gravity. Check that the session leaves coins and upgrades alone.
6. **Try a phone.** Rotate into landscape. Hold the street to the right of the giant, drag left, then lift. Check the giant stops facing left and throws in that direction. Steer with the stick and rotate the camera with a second finger. Try swiping the minimap while standing still. Check that the buttons remain accessible and the browser does not scroll.

## Beta 0.9 checks

- Start **Bus into an office**. Grab the marked bus, then drag from Throw towards the council on the right. Check the giant turns in place and the label turns mint. Release on **BUS > OFFICE** and check the result and best time.
- Repeat with the mouse and two right clicks. In Sandbox, compare the landing rings under Moon and Heavy gravity while facing down an empty road.
- Pause while aiming with a finger, then lift. Resume and check the vehicle is still in hand. Tap Throw to launch it straight ahead.

## Beta 0.8 checks

- Start Wreck both trains and grab the bus. Tap Block or press R. Watch the bus hit the street after the train arrives. Check the secret count in Statistics.
- Choose Wreck both trains and stand still. With Barry, press Stomp about half a second before each train reaches you. Try at about 28 and 22 seconds remaining. Check the results and saved best time. Retry without attacking to check the timeout.
- In Sandbox near Little Bottom Rail, watch both arms, the flashing lamps and the traffic. Grab an approaching train. If the other track is clear, the barriers should lift.
- Break one gate. Cars on that approach can proceed on green while the opposite barrier continues to work.

## Beta 0.7 checks

- Start Beat Big Brenda. Wait for the third warning, jump inside the ring on gold, then use Slam when the banner turns mint. Try staying grounded on the next quake to compare.
- Finish a challenge twice and reload the game. Check the faster time stays beside the mission and that an abandoned run cannot change it.
- Draw a helicopter toward Little Ben and watch it climb. Look for groups of responders spreading out at junctions.

## Beta 0.6 checks

- Start with Barry at the junction. Press E and then Space. On a phone, tap Jump and then the gold Slam button. Look for a combo, dust and an expanding ring. Repeat under Moon gravity.
- Go south about 20 m from spawn, then sprint east into the shop. Grab debris after it falls, turn and throw. Compare this with sprinting into the council offices.
- Hold Punch until Release appears. Let go and compare its reach with a tap. Try grabbing a nearby helicopter at response level four.
- In Sandbox, follow the tracks near Little Bottom Rail. Watch both train directions and smash a footbridge. Check the sky at 75 seconds, then return to the daylight menu.

## Beta 0.5 checks

- Tap Punch about twice a second. The second swing should show Haymaker Ready. Aim at a building and tap once more. Repeat with a car in hand and check that it stays attached until thrown.
- Wait a full second between punches to let the timer expire. Stomping should also break the chain.
- Turn Music down and keep Effects high. Return to the menu and reload to check the sliders. Listen on headphones while turning towards falling floors.
- Compare the remains of a house and a tower. Both should leave rubble you can walk through.

## Beta 0.4 checks

- Choose Giants → More Giants → Toddler Terror. Hold Run and tap Fuss once. Count four landings and check the last ring is wider.
- On a fresh profile, try The Abomination in Sandbox. Confirm it stays locked in Giants after the session.
- Beat Big Brenda in Challenges and reload. Select The Abomination and replay that challenge. Roar when Brenda raises her glove and check the warning disappears before the punch lands.

## Beta 0.3 checks

- Sprint down the opening road with Barry, turn beside the council and move back into the road. Check that the camera eases back out.
- Switch Graphics between Fast and Quality. Compare the same busy junction in both modes, including a Belly Flop. The text should stay sharp.
- Select Mega Chav and use Kick near the parked car. Try aiming it toward the petrol station one block ahead on the left.
- Select Beat Big Brenda in Challenges. Sprint out of each red circle, then close in and punch. Watch for quicker attacks below half health.
- Look for a clock tower northeast of the starting junction and a big wheel in the park to the west. Knock them down outside Sandbox and check Statistics.

## Beta 0.2 checks

- Open Giants on a fresh profile and select The Kong of Rock and Rubble. Verify the curled tail, gold sunglasses, guitar and white stage suit in the animated preview. Press Q or Riff down a busy road. Check for the guitar sound, forward shockwave and collapsing frontages.

- After banking a positive score, open Giants and choose Granzilla. Reload and confirm the same character appears in the skyline. Start a run, press Q and move between buildings during the three swings.
- In Sandbox switch back to Barry and choose low gravity. Throw a bus into a tower. Look for sections tumbling away from the impact and a second burst of dust when the top floor lands.
- Draw pursuing police around a block, demolish the building and see whether they cut across its footprint. When a tank targets you, turn back before the countdown ends.

For a bug report, include device, browser, game mode, settings and the last few actions. A screenshot helps with camera or layout problems.

## Publishing

The repository's Pages environment accepts main. Review the pull request and its checks, then merge to trigger the Pages job. The deployment job reports the live URL on success. Publishing the Codex cloud environment is a separate action in environment settings.
