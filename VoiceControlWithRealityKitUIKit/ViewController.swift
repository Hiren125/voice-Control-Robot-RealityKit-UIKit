//
//  ViewController.swift
//  VoiceControlWithRealityKitUIKit
//
//  Created by Hiren on 05/01/25.
//

import ARKit
import RealityKit
import UIKit
import Speech


class ViewController: UIViewController {
    
    //show tap here text first then show cake with happy birth day text
    //use flag to it.
    
    @IBOutlet weak var arView: ARView!
    
    var robotEntity : Entity?
    var moveToLocation :Transform = Transform()
    var movememtDuration: Double = 5.0
    var currentObjectToShow : String = "robot"
    
    let speechRecognizer : SFSpeechRecognizer? = SFSpeechRecognizer()
    let speechRequest = SFSpeechAudioBufferRecognitionRequest()
    var speechTask = SFSpeechRecognitionTask()
    
    
    let audioEngine = AVAudioEngine()
    let audioSession = AVAudioSession.sharedInstance()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        startPlaneDetection()
        
        //load 3D Model
        do {
            robotEntity = try Entity.load(named: currentObjectToShow)
        } catch (let error) {
            debugPrint(error.localizedDescription)
        }
        
        arView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTapGesture(recognizer:))))
       // startSpeechRecognizer()
        
    }
    
    private func startSpeechRecognizer(){
        
        //permissions
        requestPermission()
        
        //audio record
        startAudioRecording()
        
        //speech recognizer
        speechRecognize()
        
        
    }
    
    private func requestPermission(){
        SFSpeechRecognizer.requestAuthorization { authorizationStatus in
            if authorizationStatus == .authorized{
                
            }
            else if authorizationStatus == .notDetermined{
                
            }
            else if authorizationStatus == .denied{
                
            }
            else if authorizationStatus == .restricted{
                
            }
        }
    }
    private func startAudioRecording() {
        
        //input node
        
        let node = audioEngine.inputNode
        let recordingFormat = node.outputFormat(forBus: 0)
        
        node.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            //pass audio samples to speech recognizer
            self.speechRequest.append(buffer)
        }
        
        //start audio engine
        do {
            try audioSession.setCategory(.record, mode: .measurement,options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            audioEngine.prepare()
            try audioEngine.start()
            
        } catch (let error) {
            print(error.localizedDescription)
        }
    }
    private func speechRecognize(){
        //check availability
        
        
        guard let speechRecognizer = SFSpeechRecognizer() else {
            debugPrint("speech recognizer not available")
            return
        }
        if speechRecognizer.isAvailable == false{
            debugPrint("speech recognizer not working")
        }
        
        
        var count = 0
        
        //Task - recognize text
        speechTask = speechRecognizer.recognitionTask(with: speechRequest, resultHandler: { result, error in
            count = count + 1
            if count == 1{
                guard let result = result else {
                    return
                }
                let recognizedText = result.bestTranscription.segments.last
                self.move(direction: recognizedText?.substring.lowercased() ?? "forward")
            }
            else if count >= 3{
                count = 0
            }
        })
    }
    
    
    
    private func move(direction:String){
        
        debugPrint("================== \(direction) ================== ")
        switch direction{
        case "forward":
            moveToLocation.translation = (robotEntity?.transform.translation)! + simd_float3(x: 0, y: 0, z: 30) // 20 is in cm
            robotEntity?.move(to: moveToLocation, relativeTo: robotEntity, duration: movememtDuration)
            
            //walk animation to robot
            walkAnimation(movememtDuration: movememtDuration)
        case "back":
            moveToLocation.translation = (robotEntity?.transform.translation)! + simd_float3(x: 0, y: 0, z: -30) // 20 is in cm
            robotEntity?.move(to: moveToLocation, relativeTo: robotEntity, duration: movememtDuration)
            
            //walk animation to robot
            walkAnimation(movememtDuration: movememtDuration)
            
        case "left":
                        let rotateAngle = simd_quatf(angle: GLKMathDegreesToRadians(90), axis: SIMD3(x:0,y:1,z:0))
//            let rotateAngle = simd_quatf(angle: Float(90).degreesToRadians, axis: SIMD3(x: 0, y: 1, z: 0))
            robotEntity?.setOrientation(rotateAngle, relativeTo: robotEntity)
        case "right":
            let rotateAngle = simd_quatf(angle: GLKMathDegreesToRadians(-90), axis: SIMD3(x:0,y:1,z:0))
            robotEntity?.setOrientation(rotateAngle, relativeTo: robotEntity)
            
        default:
            break
        }
    }
    
    private func walkAnimation(movememtDuration: Double) {
        guard let robotEntity = robotEntity else {
            print("Robot entity is not initialized")
            return
        }
        
        if let walkAnimation = robotEntity.availableAnimations.first {
            //    print("Starting walk animation: \(walkAnimation.name)")
            robotEntity.playAnimation(walkAnimation.repeat(duration: movememtDuration), transitionDuration: 0.5)
        } else {
            print("Walk animation not found for robot entity")
        }
    }
    
    
    private func placeObject(object : Entity, worldPosition : SIMD3<Float>){
        
        //anchor
        
        let anchor = AnchorEntity(world: worldPosition)
        
        //tie modal to anchor
        anchor.addChild(object)
        
        //anchor to scene
        arView.scene.addAnchor(anchor)
    }
    private func startPlaneDetection(){
        
        arView.automaticallyConfigureSession = true
        
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = .horizontal
        configuration.automaticImageScaleEstimationEnabled = true
        
        arView.session.run(configuration)
    }
    @objc
    private func handleTapGesture(recognizer: UITapGestureRecognizer){
        
        //touch location
        let taplocation = recognizer.location(in: arView)
        let raycastResult = arView.raycast(from: taplocation, allowing: .estimatedPlane, alignment: .horizontal)
        
        if let firstResult = raycastResult.first{
            //get 3d points
            let worldPos = simd_make_float3(firstResult.worldTransform.columns.3)
            if let cakeObject = robotEntity{
                placeObject(object: cakeObject, worldPosition: worldPos)
                //            move(direction: "forward")
                                startSpeechRecognizer()
            }
        }
        
    }

    
    @IBAction func btnBackAction(_ sender: UIButton) {
        move(direction: "back")
    }
    
    @IBAction func btnLeftAction(_ sender: UIButton) {
        move(direction: "left")
    }
    
    @IBAction func btnForwardAction(_ sender: UIButton) {
        move(direction: "forward")
    }
    
    @IBAction func btnRight(_ sender: UIButton) {
        move(direction: "right")
    }
    
}






//extension FloatingPoint {
//    var degreesToRadians: Self { self * .pi / 180 }
//}
