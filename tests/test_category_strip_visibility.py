from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VIEWS = (ROOT / "daymark" / "views.py").read_text(encoding="utf-8")


def test_category_strip_has_explicit_android_geometry():
    assert 'self.category_scroll.setFixedHeight(52)' in VIEWS
    assert 'self.category_host.setFixedHeight(48)' in VIEWS
    assert 'self.category_host.setFixedSize(content_width, 48)' in VIEWS
    assert 'self.category_layout.activate()' in VIEWS


def test_category_strip_resyncs_after_visibility_and_style_changes():
    assert 'def _queue_category_strip_sync' in VIEWS
    assert 'def showEvent' in VIEWS
    assert 'def resizeEvent' in VIEWS
    assert 'QEvent.Type.StyleChange' in VIEWS
    assert 'QEvent.Type.LanguageChange' in VIEWS


def test_category_strip_never_relies_on_hidden_adjust_size():
    all_tasks = VIEWS[VIEWS.index('class AllTasksView'):VIEWS.index('class HistoryView')]
    assert 'category_host.adjustSize()' not in all_tasks
    assert 'ScrollBarAlwaysOff' in all_tasks


def test_category_strip_gets_real_width_when_shown_from_hidden_page(tmp_path):
    """Behavioral check of the Android bug: a strip built while its page is hidden must not stay zero-sized."""
    from daymark.database import Database
    from daymark.qt import QApplication, QLabel, QStackedWidget
    from daymark.views import AllTasksView

    app = QApplication.instance() or QApplication([])
    db = Database(tmp_path / "daymark.sqlite3")
    try:
        db.add_category("Strip test A", "#3b82f6")
        db.add_category("Strip test B", "#22c55e")

        stack = QStackedWidget()
        stack.resize(360, 640)
        stack.addWidget(QLabel("another page"))
        view = AllTasksView(db)
        stack.addWidget(view)
        stack.show()

        # Categories are loaded while the tasks page is still hidden.
        view.set_categories(db.categories())
        for _ in range(5):
            app.processEvents()

        stack.setCurrentWidget(view)
        deadline = 50
        while deadline and view.category_host.width() < 100:
            app.processEvents()
            deadline -= 1

        chips = list(view._category_buttons.values())
        assert len(chips) == len(db.categories()) + 1  # "All" + each category
        assert view.category_host.height() == 48
        needed = sum(chip.sizeHint().width() for chip in chips)
        assert view.category_host.width() >= needed
        assert all(chip.isVisible() for chip in chips)
        stack.close()
    finally:
        db.close()
