import SwiftUI

/// A compact lane display. Embed this view in GeoPulse's existing navigation panel.
struct LaneGuidanceView: View {
    let maneuver: LaneGuidanceManeuver

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let instruction = maneuver.instruction, !instruction.isEmpty {
                Text(instruction)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)
            }

            if let lanes = maneuver.lanes, !lanes.isEmpty {
                HStack(alignment: .center, spacing: 8) {
                    ForEach(lanes.indices, id: \.self) { index in
                        LaneGuidanceLaneView(
                            lane: lanes[index],
                            isRecommended: LaneGuidanceMapper
                                .recommendedLaneIndexes(for: lanes)
                                .contains(index),
                            isValid: lanes[index].isValid
                        )
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        }
    }
}

private struct LaneGuidanceLaneView: View {
    let lane: LaneGuidanceLane
    let isRecommended: Bool
    let isValid: Bool

    private var laneColor: Color {
        if isRecommended {
            return .green
        }
        return isValid ? .blue : .secondary
    }

    private var laneBackground: Color {
        if isRecommended {
            return Color.green.opacity(0.12)
        }
        return isValid
            ? Color.blue.opacity(0.10)
            : Color.secondary.opacity(0.08)
    }

    var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 1) {
                ForEach(lane.directionValues.indices, id: \.self) { index in
                    Image(systemName: lane.directionValues[index].symbolName)
                        .font(.system(size: 19, weight: .bold))
                        .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 32)

            Rectangle()
                .fill(laneColor.opacity(isValid ? 1 : 0.45))
                .frame(height: 4)
                .clipShape(Capsule())
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity)
        .foregroundColor(laneColor)
        .background(
            RoundedRectangle(cornerRadius: 9)
                .fill(laneBackground)
        )
        .accessibilityLabel(
            LaneGuidanceMapper.directionLabel(for: lane)
            + (isRecommended ? "，推荐车道" : "")
        )
    }
}
