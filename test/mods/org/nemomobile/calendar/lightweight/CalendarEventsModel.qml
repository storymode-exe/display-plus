import QtQuick 2.6
import org.nemomobile.calendar.lightweight 1.0
QtObject { enum F { FilterNone, FilterPast, FilterPastAndCurrent } property int filterMode; property date startDate; property date endDate; readonly property int totalCount: Diary.total
  function update() { ++Diary.updates } onEndDateChanged: Diary.span = Math.round((endDate - startDate) / 86400000) }
