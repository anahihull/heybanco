//
//  ChatView.swift
//  havi2.0
//
//  Claude-powered chat — with typing indicator and segment-aware context.
//

import SwiftUI

struct ChatView: View {
    @EnvironmentObject var state: AppState
    @State private var draft: String = ""

    private let suggestions = ["¿Qué promos tengo?",
                               "Ver mis suscripciones",
                               "¿Cómo puedo invertir?",
                               "¿Tengo pagos fallidos?",
                               "¿Cuál es mi riesgo de churn?"]

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(state.chatMessages) { msg in
                            MessageBubble(message: msg, segmentColor: state.segment.color)
                                .id(msg.id)
                        }
                    }
                    .padding(16)
                }
                .onChange(of: state.chatMessages.count) { _, _ in
                    if let last = state.chatMessages.last?.id {
                        withAnimation { proxy.scrollTo(last, anchor: .bottom) }
                    }
                }
                .onChange(of: state.isTyping) { _, typing in
                    if typing {
                        withAnimation {
                            proxy.scrollTo("typingIndicator", anchor: .bottom)
                        }
                    }
                }
                // Typing bubble
                if state.isTyping {
                    TypingBubble(color: state.segment.color)
                        .id("typingIndicator")
                        .padding(.horizontal, 16)
                        .padding(.bottom, 4)
                }
            }

            suggestionStrip
            inputBar
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(state.segment.color.opacity(0.18))
                    .frame(width: 38, height: 38)
                Image(systemName: "sparkles")
                    .foregroundStyle(state.segment.color)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("Havi")
                    .font(.system(size: 16, weight: .bold))
                HStack(spacing: 4) {
                    Circle()
                        .fill(state.isTyping ? state.segment.color : .green)
                        .frame(width: 7, height: 7)
                        .animation(.easeInOut(duration: 0.3), value: state.isTyping)
                    Text(state.isTyping
                         ? "Pensando…"
                         : "Claude · adaptado a \(state.segment.title)")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .animation(.easeInOut(duration: 0.2), value: state.isTyping)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }

    private var suggestionStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(suggestions, id: \.self) { s in
                    Button { state.sendUserMessage(s) } label: {
                        Text(s)
                            .font(.system(size: 12, weight: .medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color(.secondarySystemGroupedBackground)))
                            .overlay(Capsule().stroke(state.segment.color.opacity(0.4), lineWidth: 1))
                            .foregroundStyle(.primary)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            TextField("Pregúntale algo a Havi…", text: $draft)
                .textFieldStyle(.plain)
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(Capsule().fill(Color(.secondarySystemGroupedBackground)))
                .disabled(state.isTyping)

            Button {
                state.sendUserMessage(draft)
                draft = ""
            } label: {
                Image(systemName: state.isTyping ? "ellipsis.circle.fill" : "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(state.segment.color)
                    .symbolEffect(.pulse, isActive: state.isTyping)
            }
            .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty || state.isTyping)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
    }
}

// MARK: - Typing indicator bubble

private struct TypingBubble: View {
    let color: Color
    @State private var phase = 0

    var body: some View {
        HStack {
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(color.opacity(0.7))
                        .frame(width: 8, height: 8)
                        .scaleEffect(phase == i ? 1.35 : 0.85)
                        .animation(
                            .easeInOut(duration: 0.4)
                                .repeatForever()
                                .delay(Double(i) * 0.15),
                            value: phase
                        )
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            Spacer(minLength: 60)
        }
        .onAppear {
            withAnimation { phase = 2 }
        }
    }
}

private struct MessageBubble: View {
    let message: ChatMessage
    let segmentColor: Color

    var body: some View {
        HStack {
            if message.sender == .user { Spacer(minLength: 40) }
            VStack(alignment: message.sender == .user ? .trailing : .leading, spacing: 2) {
                Text(message.text)
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(
                        message.sender == .user
                          ? AnyShapeStyle(segmentColor)
                          : AnyShapeStyle(Color(.secondarySystemGroupedBackground)))
                    .foregroundStyle(message.sender == .user ? .white : .primary)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            if message.sender == .bot { Spacer(minLength: 40) }
        }
    }
}

#Preview {
    let s = AppState()
    s.selectPersona(SampleData.personas[2])
    return ChatView().environmentObject(s)
}
