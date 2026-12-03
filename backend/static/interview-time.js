const careerLensInterviewTime = Object.freeze({
    toLocalParts(value) {
        const date = new Date(value);
        if (Number.isNaN(date.getTime())) {
            return { date: "", time: "" };
        }
        const localValue = new Date(
            date.getTime() - date.getTimezoneOffset() * 60000
        ).toISOString();
        return {
            date: localValue.slice(0, 10),
            time: localValue.slice(11, 16)
        };
    },
    toIso(dateValue, timeValue) {
        if (!dateValue && !timeValue) return null;
        if (!dateValue || !timeValue) {
            throw new Error("Choose both an interview date and time.");
        }
        const date = new Date(`${dateValue}T${timeValue}`);
        if (Number.isNaN(date.getTime())) {
            throw new Error("Choose a valid interview date and time.");
        }
        return date.toISOString();
    }
});

if (typeof window !== "undefined") {
    window.CareerLensInterviewTime = careerLensInterviewTime;
}
if (typeof module !== "undefined") {
    module.exports = careerLensInterviewTime;
}
