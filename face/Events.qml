import QtQuick 2.6
import org.nemomobile.calendar.lightweight 1.0

// How many calendar events are still to come or going on, from today for some
// days. Reads only how many there are, never what they say.
Item {
    id: events
    property bool lit
    property int days: 1
    readonly property int count: model.totalCount

    function look() {
        var now = new Date()
        var from = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 12)
        var to = new Date(now.getFullYear(), now.getMonth(), now.getDate() + days - 1, 12)
        // The same dates again: look afresh all the same, since events end.
        if (model.startDate && model.startDate.getTime() === from.getTime() && model.endDate.getTime() === to.getTime()) model.update()
        else { model.startDate = from; model.endDate = to }
    }
    onLitChanged: if (lit) look()
    onDaysChanged: look()
    Component.onCompleted: look()

    CalendarEventsModel { id: model; filterMode: CalendarEventsModel.FilterPast }
}
