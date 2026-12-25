# Dank Pomodoro Timer++

I built Dank Pomodoro Timer++ because I wanted a timer I could tailor to the way I work and a clearer picture of how I spend my focus time.

I started with [Dank Pomodoro Timer](https://github.com/duxlabs-dev/dux-plugin-registry/issues/334) for Dux Modular Shell (DMS) and added custom presets, configurable shortcuts, and a dashboard that brings Pomodoro and stopwatch sessions together.

## What's different?

- **Track focus time in minutes.** If you stop 18 minutes into a 25-minute session, you can still record those 18 minutes.
- **Use the stopwatch for open-ended work.** Press **Record session** to save your time alongside your Pomodoro sessions. Both count toward the same daily goal, streak, and dashboard totals.
- **Save multiple presets.** Switch between 25/5 and 50/10, or set your own work and break lengths.
- **Customize quick actions.** Choose which shortcuts appear in the timer for work, short breaks, long breaks, and the dashboard.
- **Review your progress.** Compare weeks, check your streak, and see which days and hours you spend the most time focusing.

## Related DMS plugins

[Time Manager](https://github.com/Zhainy/DmsTimeManager) lets you switch between a countdown, stopwatch, and Pomodoro timer from the bar. [DMS Clock](https://github.com/AlekseiTovkachev/dms-clock) combines Pomodoro and stopwatch controls with alarms and world clocks in DDash.

Dank Pomodoro Timer++ focuses on tracking work across sessions. For example, record 18 minutes of a Pomodoro and then 12 minutes on the stopwatch. The dashboard counts two sessions and 30 minutes toward the same daily goal.

## Timer

Choose a preset and press **Start**. For open-ended work, enable **Show Stopwatch** in the plugin settings and select it from the timer menu.

<p align="center">
  <img src="./assets/preview.png" width="396" alt="Timer set to 50 minutes, with quick actions and a chart of the last seven days">
</p>

Completed work sessions are saved automatically. Breaks never count toward your focus time.

| Control | What it does |
| --- | --- |
| **Pause** | Stops the clock so you can resume later. |
| **Record session** | Saves whole minutes worked so far and prepares a fresh timer. |
| **Reset** | Discards the current session without changing your saved history. |

## Dashboard

Open **Dashboard** to compare this week's focus time and session count with last week's. Switch between days, weeks, months, years, and weekdays to explore longer-term patterns.

<p align="center">
  <img src="./assets/dashboard.png" width="100%" alt="Dashboard showing weekly focus time, session counts, daily goals, a streak, and focus history">
</p>

Your daily goal and streak are independent. For example, you can aim for 120 minutes a day and keep your streak going with 15 minutes on a busy day.

*Both screenshots use sample data.*

## Installation

Requires **DMS 2.1 or later**. The repository includes the compiled JavaScript, so you can install the plugin directly with Git.

```sh
git clone https://github.com/niko091/dankpomodoro.git ~/.config/dms/plugins/DankPomodoroTimerPlusPlus
```

In **DMS Settings → Plugins**, scan for plugins and enable **Dank Pomodoro Timer++**. Add the widget to your bar or dock. All instances share the same timer.

To update a Git installation, run

```sh
git -C ~/.config/dms/plugins/DankPomodoroTimerPlusPlus pull --ff-only
dms ipc call plugins reload dankPomodoroTimerPlusPlus
```

## Where is my history stored?

DMS stores your focus history, session statistics, and selected preset locally in
`~/.local/state/dms/plugins/dankPomodoroTimerPlusPlus_state.json`. Back up this file if you want to move your history to another machine.

## Development

Use Node.js 22.18 or later and npm. The QML checks require Qt 6 tools. Set `QT_BIN_DIR` if they are installed outside `/usr/lib/qt6/bin`.

```sh
npm ci
npm run validate:plugin
npm run check
npm test
npm run test:qml
npm run lint:qml
npm run package
npm run verify:package
```

Edit the timer and statistics logic in `src/`. Run `npm run build` and commit the generated `Pomodoro.js` alongside your TypeScript changes.

## Credits and license

Based on [Dank Pomodoro Timer](https://github.com/duxlabs-dev/dux-plugins/tree/main/DankPomodoroTimer) by Dux Labs. Released under the [MIT License](LICENSE).
