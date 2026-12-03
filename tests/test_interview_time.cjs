const assert = require("node:assert/strict");
const test = require("node:test");
const interviewTime = require("../backend/static/interview-time.js");

test("local date and time values round-trip to the original UTC timestamp", () => {
    const previousTimezone = process.env.TZ;
    process.env.TZ = "America/Los_Angeles";
    try {
        const original = "2026-07-14T19:45:00.000Z";
        const local = interviewTime.toLocalParts(original);

        assert.deepEqual(local, { date: "2026-07-14", time: "12:45" });
        assert.equal(interviewTime.toIso(local.date, local.time), original);
    } finally {
        if (previousTimezone === undefined) delete process.env.TZ;
        else process.env.TZ = previousTimezone;
    }
});

test("empty schedules clear the date while partial schedules are rejected", () => {
    assert.equal(interviewTime.toIso("", ""), null);
    assert.throws(
        () => interviewTime.toIso("2026-07-14", ""),
        /Choose both an interview date and time/
    );
    assert.throws(
        () => interviewTime.toIso("", "12:45"),
        /Choose both an interview date and time/
    );
});
