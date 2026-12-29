// Copyright AudioKit. All Rights Reserved. Revision History at http://github.com/AudioKit/AudioKitUI/

import AudioKit
import AVFoundation
@testable import AudioKitUI
import XCTest

/// A view owns its model. When the view goes away, the model and the node it listens to have to go with it.
final class ModelReleaseTests: XCTestCase {
    func testFFTModelIsReleased() {
        assertReleased(FFTModel(), Mixer()) { $0.updateNode($1) }
    }

    func testAmplitudeModelIsReleased() {
        assertReleased(AmplitudeModel(), Mixer()) { $0.updateNode($1) }
    }

    func testRawOutputModelIsReleased() {
        assertReleased(RawOutputModel(), Mixer()) { $0.updateNode($1) }
    }

    func testSpectrumModelIsReleased() {
        assertReleased(SpectrumModel(), Mixer()) { $0.updateNode($1) }
    }

    func testSpectrogramModelIsReleased() {
        assertReleased(SpectrogramModel(), Mixer()) { $0.updateNode($1) }
    }

    #if !os(macOS) || targetEnvironment(macCatalyst)
    func testSpectrogramFlatModelIsReleased() {
        assertReleased(SpectrogramFlatModel(), Mixer()) { $0.updateNode($1) }
    }
    #endif

    func testWavetableModelIsReleased() {
        assertReleased(WavetableModel(), WaveformNode()) { $0.updateNode($1) }
    }

    private func assertReleased<Model: AnyObject, TestNode: Node>(
        _ makeModel: @autoclosure () -> Model,
        _ makeNode: @autoclosure () -> TestNode,
        file: StaticString = #filePath,
        line: UInt = #line,
        after connect: (Model, TestNode) -> Void
    ) {
        weak var model: Model?
        weak var node: TestNode?
        autoreleasepool {
            let newModel = makeModel()
            let newNode = makeNode()
            connect(newModel, newNode)
            model = newModel
            node = newNode
        }
        XCTAssertNil(model, "The model is still in memory", file: file, line: line)
        XCTAssertNil(node, "The node is still in memory", file: file, line: line)
    }
}

/// Keeps the update handler, as `DynamicOscillator` in SoundpipeAudioKit does.
private final class WaveformNode: DynamicWaveformNode {
    let connections: [Node] = []
    let avAudioNode: AVAudioNode = AVAudioMixerNode()
    private var updateHandler: ([Float]) -> Void = { _ in }

    func setWaveform(_ waveform: Table) { updateHandler(waveform.content) }
    func getWaveformValues() -> [Float] { Table(.sine).content }
    func setWaveformUpdateHandler(_ handler: @escaping ([Float]) -> Void) { updateHandler = handler }
}
