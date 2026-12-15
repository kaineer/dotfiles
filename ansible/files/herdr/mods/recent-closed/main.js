import { View, div } from "gpui-kit";
import { v_flex, h_flex, InputState, Input } from "gpui-base";
import {
  theme, run, props, closeOverlay, shared, setShared, home, checking,
} from "herdr";

const KEY = "recent-closed.dirs";
const MAX = 40;

function load() {
  const raw = shared(KEY);
  return Array.isArray(raw) ? raw.filter((e) => e && typeof e.folder === "string") : [];
}

function save(list) {
  if (checking()) return;
  setShared(KEY, list.slice(0, MAX));
}

function shortPath(folder) {
  const h = home();
  if (h && folder === h) return "~";
  if (h && folder.startsWith(h + "/")) return "~" + folder.slice(h.length);
  return folder;
}

function rowKey(row) {
  return `${row.machine ?? ""}\0${row.folder}`;
}

function matches(row, q) {
  if (!q) return true;
  const hay = [shortPath(row.folder), row.folder, row.space, row.tab, row.machine]
    .filter(Boolean)
    .join(" ")
    .toLowerCase();
  return hay.includes(q);
}

export default class RecentClosed extends View {
  init(_props, cx) {
    this.at = 0;
    this.filter = "";
    this.handle = cx.focus_handle();
    this.input = InputState.new({ placeholder: "Filter folders…" });
    this.input.on("change", (_e, cx) => {
      this.filter = this.input.value();
      this.at = 0;
      cx.notify();
    });
    this.input.on("submit", () => this.openAt(this.at));
    if (props()?.overlay) {
      this.input.focus();
      cx.timer.after(0, () => this.input.focus());
    }
  }

  rows() {
    const q = this.filter.trim().toLowerCase();
    return load().filter((row) => matches(row, q));
  }

  openAt(i) {
    const row = this.rows()[i];
    if (!row) return;
    const args = { folder: row.folder };
    if (row.machine) args.machine = row.machine;
    run("space.new", args);
    if (props()?.overlay) closeOverlay(props().overlay);
  }

  removeAt(i, cx) {
    const rows = this.rows();
    const row = rows[i];
    if (!row) return;
    const k = rowKey(row);
    save(load().filter((x) => rowKey(x) !== k));
    this.at = Math.min(this.at, Math.max(0, rows.length - 2));
    cx.notify();
  }

  clear(cx) {
    save([]);
    this.at = 0;
    this.filter = "";
    this.input.set_value("");
    cx.notify();
  }

  move(delta, cx) {
    const n = this.rows().length;
    if (!n) return;
    this.at = (this.at + delta + n * 10) % n;
    cx.notify();
  }

  key(e, cx) {
    const ks = e.keystroke;
    const ctrl = !!e.modifiers?.control;
    if (ks === "escape" || e.key === "escape") {
      closeOverlay(props().overlay);
      cx.stop_propagation();
      return true;
    }
    if (ks === "ctrl-n" || (e.key === "n" && ctrl) || e.key === "down") {
      this.move(1, cx);
      cx.stop_propagation();
      return true;
    }
    if (ks === "ctrl-p" || (e.key === "p" && ctrl) || e.key === "up") {
      this.move(-1, cx);
      cx.stop_propagation();
      return true;
    }
    if (ks === "enter" || e.key === "enter") {
      this.openAt(this.at);
      cx.stop_propagation();
      return true;
    }
    // ctrl-x is cut inside Input and never reaches us; ctrl-d works (same as picker).
    if (ks === "ctrl-d" || (e.key === "d" && ctrl)) {
      this.removeAt(this.at, cx);
      cx.stop_propagation();
      return true;
    }
    if (ks === "ctrl-u" || (e.key === "u" && ctrl)) {
      this.clear(cx);
      cx.stop_propagation();
      return true;
    }
    return false;
  }

  render() {
    const t = theme();
    if (!props()?.overlay) {
      return div().w(0).h(0);
    }

    const all = load();
    const rows = this.rows();
    this.at = rows.length ? Math.min(this.at, rows.length - 1) : 0;

    return v_flex().id("recent-closed").size_full().bg(t.popover).p(12).gap(8).text_size(13)
      .track_focus(this.handle)
      .on_key_down((e, cx) => this.key(e, cx))
      .child(h_flex().items_center().justify_between()
        .child(div().font_semibold().text_color(t.foreground).child("Recent closed folders"))
        .child(h_flex().gap(8).text_size(11).text_color(t.dim)
          .child("ctrl-n/p · Enter · ctrl-d · Esc")
          .when(all.length > 0, (el) => el.child(div().id("clear").text_color(t.muted).hover((s) => s.text_color(t.foreground))
            .on_click((_e, cx) => this.clear(cx)).child("clear")))))
      .child(h_flex().h(34).flex_none().px(10).gap(8).items_center().rounded(8).border_1()
        .border_color(t.accent).bg(t.background)
        .on_key_down((e, cx) => { this.key(e, cx); })
        .child(Input.new(this.input).flex_1().h_full().text_size(12.8).text_color(t.foreground)
          .accessibility_label("Filter recent folders")
          .on_key_down((e, cx) => { this.key(e, cx); })))
      .when(!all.length, (el) => el.child(div().flex_1().p(16).text_color(t.muted)
        .child("Nothing yet. Close a tab — its folder lands here.")))
      .when(all.length > 0 && !rows.length, (el) => el.child(div().flex_1().p(16).text_color(t.muted)
        .child("No matches.")))
      .when(rows.length > 0, (el) => el.child(v_flex().flex_1().min_h(0).gap(2).overflow_y_scrollbar()
        .children(rows.map((row, i) => {
          const on = i === this.at;
          const label = shortPath(row.folder);
          const meta = [row.machine, row.space, row.tab].filter(Boolean).join(" · ");
          return h_flex().id(`rc-${i}`).px(10).py(8).gap(8).rounded(7).items_center()
            .bg(on ? t.selected : t.popover)
            .hover((s) => s.bg(t.hover))
            .on_click(() => this.openAt(i))
            .child(v_flex().flex_1().min_w(0).gap(2)
              .child(div().truncate().text_color(on ? t.foreground : t.muted).child(label))
              .when(Boolean(meta), (x) => x.child(div().text_size(11).text_color(t.dim).truncate().child(meta))))
            .child(div().id(`rm-${i}`).px(6).py(2).rounded(4).text_size(11).text_color(t.dim)
              .hover((s) => s.bg(t.raised).text_color(t.foreground))
              .on_click((_e, cx) => { cx.stop_propagation(); this.removeAt(i, cx); })
              .child("×"));
        }))));
  }
}
